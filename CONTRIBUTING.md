# Contributing to HealthFirst

Thank you for helping build HealthFirst (healthfii). This document describes how we work in this repository day to day.

## Product alignment

- Read [`spec.md`](./spec.md) before substantial UI or client changes. The iOS implementation should stay aligned with that document unless product explicitly updates the spec.

## Branching and merge policy

- Create **feature branches** off `main` (or the active integration branch your team agrees on).
- Open a **pull request** with a clear description of intent, risk, and test evidence.
- **Tech Lead** is the merge gate for `main`: pull requests need Tech Lead **review and approval** before merge. Default merge strategy is **squash** unless Tech Lead calls an exception for a given change.
- Keep PRs focused; avoid unrelated refactors mixed with feature work.

## Local checks (required before requesting review)

```bash
npm install
npm run lint
npm run build
npm test
```

For iOS changes, build and run in Xcode (or `xcodebuild` as in [`README.md`](./README.md)) and note simulator/device details in the PR.

## Code style

- TypeScript / JavaScript: **Biome** (`npm run lint`, `npm run format`).
- Swift: follow existing project conventions and Xcode defaults unless the team adopts a stricter style guide.

## Defects and UAT

- File bugs with enough context to reproduce. GitHub: use [`.github/ISSUE_TEMPLATE/bug_report.md`](./.github/ISSUE_TEMPLATE/bug_report.md).
- QA / UAT sign-off follows team **UAT entry/exit** rules; attach logs, commit SHA, and environment when reporting issues.

## Security and secrets

- Do not commit API keys, provisioning profiles, or personal health data.
- Use environment-specific configuration patterns agreed with Tech Lead / CTO.

## Questions

- **Product priority or release timing:** CEO.
- **Architecture, infra, or cross-team execution:** CTO.
- **Merge policy exception or incident ownership:** Tech Lead (with a short note in the issue or PR if policy is intentionally bent).
