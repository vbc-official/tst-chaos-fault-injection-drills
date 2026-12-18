#!/usr/bin/env python3
"""Python runner and input validator for tst-chaos-fault-injection-drills."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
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
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
