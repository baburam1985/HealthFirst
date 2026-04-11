# HealthFirst (healthfii)

HealthFirst is an iOS-focused product that helps shoppers at **Costco**, **Fred Meyer** (Kroger family), and **Walmart** understand packaged foods from a **health and ingredients** perspective—barcode lookup, interpreted signals, a composite score, and retailer-scoped alternatives. Product scope, flows, and engineering boundaries live in [`spec.md`](./spec.md).

## Repository layout

| Path | Purpose |
|------|---------|
| `spec.md` | MVP product specification—source of truth for what we build |
| `ios/HealthFirst/` | SwiftUI iOS app (`HealthFirst.xcodeproj`) |
| `src/` | TypeScript sources (tooling / server entrypoints as the project evolves) |
| `tests/` | Vitest tests |
| `.github/` | CI and issue templates |

## Prerequisites

- **Node.js** (LTS recommended) for scripts, lint, and tests
- **Xcode** (current stable) for the iOS target

## TypeScript tooling

```bash
npm install
npm run build    # Typecheck via tsc
npm test         # Vitest
npm run lint     # Biome
```

## iOS app

Open the Xcode project:

```bash
open ios/HealthFirst/HealthFirst.xcodeproj
```

Build the iOS scheme from the command line (Simulator example):

```bash
xcodebuild -project ios/HealthFirst/HealthFirst.xcodeproj \
  -scheme HealthFirst \
  -destination 'platform=iOS Simulator,name=iPhone 16' \
  build
```

Adjust the simulator name to match your installed runtimes.

## Contributing

See [`CONTRIBUTING.md`](./CONTRIBUTING.md) for branch policy, review expectations, and how to file defects.

## Disclaimer

HealthFirst provides **non-clinical** interpretation of nutrition and ingredient data. It is **not** medical advice. See `spec.md` for trust, methodology, and compliance framing.
