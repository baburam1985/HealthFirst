# Dependency and vulnerability triage (HealthFirst)

## Automated updates

Dependabot opens grouped weekly PRs for npm development dependencies. Major version bumps are excluded from automation; those are handled deliberately after Tech Lead review.

## `npm audit` cadence

| Severity | Response time | Owner |
| --- | --- | --- |
| Critical / High | Same business day | Tech Lead (or CTO if TL unavailable) |
| Moderate | Within 5 business days | Tech Lead |
| Low / informational | Rolled into the next weekly Dependabot merge window | Tech Lead |

CI runs `npm audit` at `high` threshold on every push and pull request to `main`. If audit fails, treat it as a release blocker until resolved or explicitly waived with a documented reason in the PR.

## Waivers

Waiving a known vulnerability requires a PR comment linking the advisory, why the upgrade is deferred, and the planned remediation date.
