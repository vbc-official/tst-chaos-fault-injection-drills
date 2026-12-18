# Controlled Fault Injection and Resilience Verification Drills (Diễn tập tiêm lỗi có kiểm soát và kiểm chứng khả năng chịu lỗi)

> **Category / Danh mục:** Testing, Debugging & Quality | **Repository:** `vbc-official/tst-chaos-fault-injection-drills` | **License:** MIT

- **EN:** Validates timeouts, retries, circuit breakers, and graceful degradation by injecting controlled faults (latency, HTTP 5xx, packet drop, dependency outage) in staging or isolated tests.
- **VI:** **Diễn tập tiêm lỗi có kiểm soát và kiểm chứng khả năng chịu lỗi** - Kiểm chứng timeout, retry, circuit breaker và suy giảm êm ái bằng cách tiêm lỗi có kiểm soát (độ trễ, HTTP 5xx, mất gói, sập dịch vụ phụ thuộc) trong môi trường cô lập.

---

## 1. Overview & Core Capabilities / Tổng quan & Chức năng

This bilingual SEO skill equips AI agents and practitioners with a complete, repeatable execution workflow for **Controlled Fault Injection and Resilience Verification Drills** (**Diễn tập tiêm lỗi có kiểm soát và kiểm chứng khả năng chịu lỗi**):
1. **Input Schema Enforcement / Kiểm tra đầu vào:** Validates 4 required input fields before execution begins.
2. **Structured 5-Step Workflow / Quy trình 5 bước chuẩn:** Guides execution from discovery and standards checks through final deliverable generation.
3. **Guardrails & Quality Gate / Kiểm soát chất lượng:** Enforces domain rules, highlights common failure modes, and provides a 4-item verification checklist.

## 2. When to Use & Sample Prompts / Khi nào sử dụng & Câu lệnh mẫu

- Verifying that a service degrades gracefully when Redis, a third-party API, or a read replica goes down or stalls.
- Testing timeout budgets, exponential backoff + jitter, and circuit-breaker open/half-open transitions.
- Running pre-launch GameDay drills on critical distributed workflows.

**Sample Prompts (EN / VI):**
- *"Use `tst-chaos-fault-injection-drills` to execute Controlled Fault Injection and Resilience Verification Drills for my current project."*
- *"Áp dụng skill `tst-chaos-fault-injection-drills` (Diễn tập tiêm lỗi có kiểm soát và kiểm chứng khả năng chịu lỗi) cho dự án hiện tại và xuất checklist nghiệm thu."*
- *"Generate the required input template and verification checklist for Controlled Fault Injection and Resilience Verification Drills."*

## 3. Core Principles & Standards / Nguyên tắc & Tiêu chuẩn

- Define a clear Steady-State Hypothesis and explicit Abort Criteria before injecting any fault.
- Start with the smallest blast radius (unit/staging/canary) and never run unapproved chaos experiments in production.
- Verify that retries use bounded attempts with jitter and respect overall request deadlines (no retry storms).
- Confirm alerts fire, dashboards reflect the degradation, and the system self-recovers when the fault is removed.

## 4. Required Inputs / Dữ liệu đầu vào

| Input Field | Requirement & Format |
| :--- | :--- |
| **Target System & Env** | Isolated staging/test environment and explicit permission scope. |
| **Steady-State Metric** | Normal baseline success rate, latency, and fallback behavior. |
| **Fault Scenario** | Dependency to fault (DB replica, Redis, payment/email API) and fault type (delay, 503, drop). |
| **Abort Condition** | Exact threshold or manual kill-switch that immediately stops the drill. |

**Sample JSON Payload (`input.json`):**
```json
{
  "Target System & Env": "<Isolated staging/test environment and explicit p>",
  "Steady-State Metric": "<Normal baseline success rate, latency, and fallb>",
  "Fault Scenario": "<Dependency to fault (DB replica, Redis, payment/>",
  "Abort Condition": "<Exact threshold or manual kill-switch that immed>"
}
```

## 5. Step-by-Step Workflow / Quy trình thực hiện từng bước

### Step 1: Formulate Steady-State Hypothesis and Blast Radius
  - Write the hypothesis: e.g., 'When Redis times out for 500ms, API latency stays < 400ms and falls back to DB without 500 errors.'
  - Confirm the blast radius is strictly contained to the test/staging environment with an instant rollback switch.

### Step 2: Verify Timeout, Retry, and Fallback Configs First
  - Inspect client timeouts, max retries, and circuit-breaker thresholds before running the drill.
  - Ensure no unbounded retries or missing `AbortSignal.timeout()` exist.

### Step 3: Inject Controlled Fault
  - Inject the fault using Toxiproxy, MSW/WireMock fault simulation, iptables/tc, or Chaos Mesh in staging.
  - Observe request latency, error rates, thread/connection pools, and logs in real time.

### Step 4: Verify Graceful Degradation and Self-Recovery
  - Confirm fallback paths activate, circuit breakers trip, and upstream callers do not hang indefinitely.
  - Remove the fault and verify the system recovers to steady state automatically without manual restarts.

### Step 5: Document Findings and Harden Weaknesses
  - Record any cascading failures, missing timeouts, or noisy/missing alerts.
  - Convert discovered failure modes into automated integration tests.

## 6. Rules, Formulas & Guardrails / Quy tắc & Định mức kiểm soát

- Deadline Budget Rule: `sum(timeout * (1 + retries))` must be strictly less than the caller's outer timeout.
- Jitter Rule: Exponential backoff must include randomized jitter to prevent thundering-herd retry storms.
- Instant-Abort Rule: Every fault injection must have a verified one-command stop/rollback.

## 7. Common Pitfalls & Verification Checklist / Lỗi thường gặp & Checklist nghiệm thu

### Common Pitfalls to Avoid
- [!] Configuring retries on a non-idempotent POST endpoint, causing duplicate orders during network timeouts.
- [!] Setting client timeout to 30s inside a 10s API gateway, causing worker pool exhaustion during slow dependency outages.
- [!] Forgetting to test recovery after the fault ends (e.g., stuck circuit breaker or stale DNS/connection pool).

### Verification Checklist
- [ ] Written steady-state hypothesis and abort criteria.
- [ ] Fault injection drill executed in isolated environment.
- [ ] Verified graceful degradation and automatic post-fault recovery.
- [ ] Follow-up fixes or automated tests for any resilience gaps found.

## 8. Installation & Repository Layout / Hướng dẫn Cài đặt & Cấu trúc Kho

### Quick Install / Cài đặt nhanh
```bash
git clone https://github.com/vbc-official/tst-chaos-fault-injection-drills.git
```

- **Antigravity Plugin:** Copy this repository into `%USERPROFILE%\.gemini\config\plugins\tst-chaos-fault-injection-drills` (Windows) or `~/.gemini/config/plugins/tst-chaos-fault-injection-drills` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** Copy `skills/tst-chaos-fault-injection-drills/` into `.agents/skills/tst-chaos-fault-injection-drills` or `.claude/skills/tst-chaos-fault-injection-drills`.

### Repository Layout / Cấu trúc tệp
```text
tst-chaos-fault-injection-drills/
├── SKILL.md                              # Bilingual EN/VI agent instruction specification
├── skills/tst-chaos-fault-injection-drills/SKILL.md         # Plugin-compatible skill path
├── plugin.json                           # Antigravity plugin manifest
├── README.md                             # Bilingual EN/VI user & SEO guide
└── assets/icon.svg
```

## License / Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
