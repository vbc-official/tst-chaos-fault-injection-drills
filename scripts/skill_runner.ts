import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
  "id": "119",
  "slug": "tst-chaos-fault-injection-drills",
  "title": "Controlled Fault Injection and Resilience Verification Drills",
  "description": "Validates timeouts, retries, circuit breakers, and graceful degradation by injecting controlled faults (latency, HTTP 5xx, packet drop, dependency outage) in staging or isolated tests.",
  "category": "Testing, Debugging & Quality",
  "language": "en",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Target System & Env",
      "detail": "Isolated staging/test environment and explicit permission scope."
    },
    {
      "field": "Steady-State Metric",
      "detail": "Normal baseline success rate, latency, and fallback behavior."
    },
    {
      "field": "Fault Scenario",
      "detail": "Dependency to fault (DB replica, Redis, payment/email API) and fault type (delay, 503, drop)."
    },
    {
      "field": "Abort Condition",
      "detail": "Exact threshold or manual kill-switch that immediately stops the drill."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Formulate Steady-State Hypothesis and Blast Radius",
      "actions": [
        "Write the hypothesis: e.g., 'When Redis times out for 500ms, API latency stays < 400ms and falls back to DB without 500 errors.'",
        "Confirm the blast radius is strictly contained to the test/staging environment with an instant rollback switch."
      ]
    },
    {
      "stepTitle": "Verify Timeout, Retry, and Fallback Configs First",
      "actions": [
        "Inspect client timeouts, max retries, and circuit-breaker thresholds before running the drill.",
        "Ensure no unbounded retries or missing `AbortSignal.timeout()` exist."
      ]
    },
    {
      "stepTitle": "Inject Controlled Fault",
      "actions": [
        "Inject the fault using Toxiproxy, MSW/WireMock fault simulation, iptables/tc, or Chaos Mesh in staging.",
        "Observe request latency, error rates, thread/connection pools, and logs in real time."
      ]
    },
    {
      "stepTitle": "Verify Graceful Degradation and Self-Recovery",
      "actions": [
        "Confirm fallback paths activate, circuit breakers trip, and upstream callers do not hang indefinitely.",
        "Remove the fault and verify the system recovers to steady state automatically without manual restarts."
      ]
    },
    {
      "stepTitle": "Document Findings and Harden Weaknesses",
      "actions": [
        "Record any cascading failures, missing timeouts, or noisy/missing alerts.",
        "Convert discovered failure modes into automated integration tests."
      ]
    }
  ],
  "rules": [
    "Deadline Budget Rule: `sum(timeout * (1 + retries))` must be strictly less than the caller's outer timeout.",
    "Jitter Rule: Exponential backoff must include randomized jitter to prevent thundering-herd retry storms.",
    "Instant-Abort Rule: Every fault injection must have a verified one-command stop/rollback."
  ],
  "pitfalls": [
    "Configuring retries on a non-idempotent POST endpoint, causing duplicate orders during network timeouts.",
    "Setting client timeout to 30s inside a 10s API gateway, causing worker pool exhaustion during slow dependency outages.",
    "Forgetting to test recovery after the fault ends (e.g., stuck circuit breaker or stale DNS/connection pool)."
  ],
  "checklist": [
    "Written steady-state hypothesis and abort criteria.",
    "Fault injection drill executed in isolated environment.",
    "Verified graceful degradation and automatic post-fault recovery.",
    "Follow-up fixes or automated tests for any resilience gaps found."
  ]
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
