#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="119"
SKILL_SLUG="tst-chaos-fault-injection-drills"
REPO_URL="https://github.com/vbc-official/tst-chaos-fault-injection-drills.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Target System & Env" "Isolated staging/test environment and explicit permission scope."
  printf '  - %s: %s\n' "Steady-State Metric" "Normal baseline success rate, latency, and fallback behavior."
  printf '  - %s: %s\n' "Fault Scenario" "Dependency to fault (DB replica, Redis, payment/email API) and fault type (delay, 503, drop)."
  printf '  - %s: %s\n' "Abort Condition" "Exact threshold or manual kill-switch that immediately stops the drill."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Written steady-state hypothesis and abort criteria."
  printf '%s\n' "2. [ ] Fault injection drill executed in isolated environment."
  printf '%s\n' "3. [ ] Verified graceful degradation and automatic post-fault recovery."
  printf '%s\n' "4. [ ] Follow-up fixes or automated tests for any resilience gaps found."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --playbook)
    printf 'Workflow Playbook for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. Formulate Steady-State Hypothesis and Blast Radius"
  printf '   - %s\n' "Write the hypothesis: e.g., 'When Redis times out for 500ms, API latency stays < 400ms and falls back to DB without 500 errors.'"
  printf '   - %s\n' "Confirm the blast radius is strictly contained to the test/staging environment with an instant rollback switch."
  printf '%s\n' "2. Verify Timeout, Retry, and Fallback Configs First"
  printf '   - %s\n' "Inspect client timeouts, max retries, and circuit-breaker thresholds before running the drill."
  printf '   - %s\n' "Ensure no unbounded retries or missing `AbortSignal.timeout()` exist."
  printf '%s\n' "3. Inject Controlled Fault"
  printf '   - %s\n' "Inject the fault using Toxiproxy, MSW/WireMock fault simulation, iptables/tc, or Chaos Mesh in staging."
  printf '   - %s\n' "Observe request latency, error rates, thread/connection pools, and logs in real time."
  printf '%s\n' "4. Verify Graceful Degradation and Self-Recovery"
  printf '   - %s\n' "Confirm fallback paths activate, circuit breakers trip, and upstream callers do not hang indefinitely."
  printf '   - %s\n' "Remove the fault and verify the system recovers to steady state automatically without manual restarts."
  printf '%s\n' "5. Document Findings and Harden Weaknesses"
  printf '   - %s\n' "Record any cascading failures, missing timeouts, or noisy/missing alerts."
  printf '   - %s\n' "Convert discovered failure modes into automated integration tests."
    printf '\nRules & Guardrails:\n'
  printf '  * %s\n' "Deadline Budget Rule: `sum(timeout * (1 + retries))` must be strictly less than the caller's outer timeout."
  printf '  * %s\n' "Jitter Rule: Exponential backoff must include randomized jitter to prevent thundering-herd retry storms."
  printf '  * %s\n' "Instant-Abort Rule: Every fault injection must have a verified one-command stop/rollback."
    ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
