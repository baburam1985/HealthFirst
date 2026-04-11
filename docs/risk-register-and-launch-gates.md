# HealthFirst (healthfii) — Risk register & MVP launch readiness gates

Living document. **Owner:** CTO. **Review cadence:** update when architecture, data vendors, or App Store posture changes. **MVP ship decision** still requires QA/UAT signoff against these gates plus human/product approval.

**Product reference:** [`spec.md`](../spec.md)

---

## 1. Risk register

| ID | Area | Risk | Impact | Likelihood | Mitigation / controls | Owner |
|----|------|------|--------|------------|------------------------|-------|
| R-DATA-01 | Data correctness | Wrong nutrition, ingredients, or retailer mapping erodes trust or causes bad substitutions | High | Med | Golden dataset (per `spec.md` §12); “report wrong data” path; versioned `ScoringModel`; clear “partial facts” UX | Tech Lead + iOS |
| R-DATA-02 | Data sourcing | License / ToS violations from feeds or scraping | High | Low–Med | Prefer contractual/public APIs; legal review of sources; no silent scraping of restricted sites | CTO |
| R-SCORE-01 | Scoring | User backlash if score feels arbitrary vs Yuka/Nutri-Score | Med | Med | Methodology screen; never imply cross-app score compatibility (`spec.md` §7, §2.3) | Product + Eng |
| R-LEGAL-01 | Claims | App Store / regulatory friction on health language | High | Med | Non-medical disclaimers; avoid disease/treatment claims; App Store copy review (`spec.md` §13 open question 1) | CEO + counsel (human) |
| R-PRIV-01 | Privacy | Camera or analytics overreach vs user expectations | Med | Low | Camera for barcode only; no shelf photo retention in MVP (`spec.md` §11) | iOS + QA |
| R-AUTH-01 | Auth / session | If accounts ship: weak session handling, token leakage | High | Low (optional MVP auth) | Threat model if auth added; secure storage; minimal PII (`spec.md` §9) | Tech Lead |
| R-OFFLINE-01 | Offline / perf | Stale cache shown as fresh; slow scan → abandon | Med | Med | Stale banner for cached responses; scan latency budget; offline messaging (`spec.md` A.6) | iOS |
| R-API-01 | Backend / network | Upstream feed or Product API outage with poor degradation | Med | Med | 503 + retry hint mapping; client-friendly error screens (`spec.md` A.6) | Tech Lead |
| R-OBS-01 | Observability | Cannot detect scoring/catalog regressions in production | Med | Med | Structured logs/metrics for API errors, scoring version, catalog build id; alerting on SLO basics | CTO |
| R-REL-01 | Release / rollback | Bad release stuck in field; no rollback path | High | Low | Phased rollout (TestFlight → prod); feature flags for risky surfaces; hotfix process | Tech Lead |
| R-STORE-01 | Distribution | App Review rejection or metadata mismatch | Med | Med | Review guidelines checklist; privacy nutrition labels accurate; demo account if needed | iOS + QA |
| R-ALT-01 | Alternatives logic | “Same retailer” cards show items shopper cannot buy | High | Med | Honest availability copy (`spec.md` §4); tests on alternative picker invariants (`spec.md` A.7) | Eng + QA |

---

## 2. MVP launch readiness gates

These are **binary gates** for calling the HealthFirst MVP **shippable** (TestFlight and/or App Store as agreed). Evidence should be linked in the release ticket or CI.

### 2.1 Product & trust

- [ ] **G-P1 — Spec alignment:** Core flows in `spec.md` §6 (retailer context, scan + manual GTIN, product detail fields, alternatives block rules) implemented or explicitly deferred with CEO-approved cut list.
- [ ] **G-P2 — Methodology & disclaimers:** In-app methodology entry and non-medical positioning visible where spec requires (`spec.md` §6.3, §7).
- [ ] **G-P3 — Retailer honesty:** UI never claims finer-grained store availability than data supports (`spec.md` §4, A.6).

### 2.2 Quality & data

- [ ] **G-Q1 — Golden dataset:** ~30 GTINs × 3 retailers (per `spec.md` §12) exercised in automated or documented manual runs; failures tracked.
- [ ] **G-Q2 — Scoring regression:** Golden vectors / fixtures pass in CI (shared package or server) (`spec.md` §12, Appendix A).
- [ ] **G-Q3 — QA / UAT signoff:** QA completes UAT entry/exit per QA `AGENTS.md` and logs defects with repro template ([`.github/ISSUE_TEMPLATE/bug_report.md`](../.github/ISSUE_TEMPLATE/bug_report.md)).

### 2.3 Security, privacy, compliance

- [ ] **G-S1 — Privacy nutrition:** App Store privacy labels and in-app disclosures match actual behavior (`spec.md` §11).
- [ ] **G-S2 — Data handling review:** If any PII or analytics: collection minimized, documented, and tested; if no accounts, confirm no accidental telemetry of scan content beyond necessary API calls.

### 2.4 Engineering & operations

- [ ] **G-E1 — CI green:** Lint/format and test + build gates enforced on `main` (per engineering tickets, e.g. CI and lint workstreams).
- [ ] **G-E2 — Observability baseline:** Production (or staging) can answer “what `scoring_model_version` and catalog build served this request?” for a sample incident.
- [ ] **G-E3 — Rollback:** Documented steps to roll back client or disable server feature flags for MVP scope.

### 2.5 App Store / distribution

- [ ] **G-A1 — TestFlight / prod checklist:** Icons, screenshots, support URL, age rating, export compliance completed.
- [ ] **G-A2 — App Review readiness:** Demo flows, test credentials if login exists, notes for reviewers prepared.

---

## 3. After MVP

Promote recurring review of **§1 Risk register** at sprint reviews. Add rows for new subsystems (payments, accounts, ads) before they ship.
