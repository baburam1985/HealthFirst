# HealthFirst — iOS MVP Product Specification

## 1. Summary

HealthFirst helps shoppers in **Costco**, **Fred Meyer** (Kroger family), and **Walmart** understand what they are buying from a **health and ingredients** perspective. The user identifies a product (primarily via **barcode**), sees **contents**, **interpreted health signals**, a **single composite health score**, and **up to three retailer-scoped alternatives**: **healthiest**, **balanced (middle ground)**, and **lowest price** (each with its own score so the user can trade off health vs. cost).

**Differentiation vs. general barcode “health” apps:** HealthFirst optimizes for **US club and mass retail**, **price-aware tradeoffs**, and **three explicit recommendation slots** tied to the same merchant context—not only a single global score or additive-only framing.

This document defines **MVP scope**, **competitive positioning**, **user flows**, **data expectations**, and **engineering boundaries** so implementation can start without unresolved product ambiguity.

---

## 2. Competitive landscape and positioning

### 2.1 Reference competitors (strengths to respect)

| Product / ecosystem | Core strength | Typical gap vs. HealthFirst MVP |
|---------------------|---------------|----------------------------------|
| **Yuka** | Polished scan UX, simple score, additive awareness, broad barcode coverage, alternative suggestions. | Alternatives are **not** reliably **same retailer / same trip**; **price** and **Costco-style** pack logic are weak; methodology debates exist—users expect **transparency**. |
| **Open Food Facts** (+ apps using it) | Free **GTIN** data, **Nutri-Score** / **NOVA** where present, community updates. | Uneven US coverage and images; **no** merchant-specific assortment or **shelf substitutes**; UX varies by client. |
| **Fooducate** | Familiar **letter grades**, barcode, some education on labels. | Less emphasis on **ingredient additives** depth vs. Yuka; **retailer-native** “what else here?” is not the hero journey. |
| **Fig** (allergen lens) | Strong **allergen / restriction** clarity for packaged foods. | Not positioned as **overall health score + price tradeoffs**; different primary job. |
| **MyFitnessPal / Cronometer** | Logging and micronutrient depth. | **Not** an in-aisle **compare and substitute** product; high friction for quick decisions. |
| **Retailer apps** (Walmart, Kroger, Costco) | **Price**, **local availability**, lists, checkout. | **No** independent **health composition score** or **cross-SKU health + price** recommendation cards. |

### 2.2 Where HealthFirst should win in MVP

1. **Merchant-grounded alternatives** — “Healthiest / balanced / cheapest **among items we model for this retailer**” beats a generic global substitute that the store may not carry.
2. **Explicit tradeoff UI** — Three cards (health / middle / cost) with **scores visible on each** reduces the mental math shoppers still do in Yuka-like flows when price matters.
3. **US retail reality** — Club sizes, private labels (Kirkland, Great Value, Kroger brands), and sodium/sugar-heavy categories should be **first-class** in copy and category baselines.

### 2.3 Parity baseline (“good enough” vs. leaders)

Users will mentally benchmark against **Yuka** and **major retailer apps**. MVP should meet or approach:

| Dimension | Parity expectation |
|-----------|-------------------|
| Scan speed & recovery | Fast scan; clear **manual GTIN** fallback; readable **“product not found”** with next steps. |
| Trust | **Methodology** screen: what increases/decreases score; data sources in plain language; **non-medical** disclaimer. |
| Product page | Image, name, key nutrients, **ingredients**, flags (allergens / key additives when data allows). |
| Alternatives | At least **one** credible substitute path; HealthFirst targets **three** scoped slots where data supports it. |

### 2.4 Deliberate non-parity (MVP scope)

- **Global barcode coverage** parity with Yuka/OFF is **not** required; **seeded catalog + GTIN merge** is acceptable if honestly messaged.
- **Cosmetics / household** — out of scope unless later; reduces confusion with “clean beauty” apps.

### 2.5 Risks inspired by competitor experience

- **Score controversy:** Publish **versioned** rules (`ScoringModel v1`) and avoid moralizing language.
- **Data errors:** Allow **“report wrong data”** (even if MVP only captures email/JSON payload) to build trust.
- **Retailer relations:** Prefer **APIs and licensed feeds** over brittle scraping; Terms of Use compliance is a release gate.

---

## 3. Problem and Outcome

**Problem:** Packaged food labels are dense; comparing “better for you” options **in the store you are in**—with **real prices and sizes**—is slow and error-prone. Generic apps suggest substitutes the shopper **cannot buy on the same trip**.

**Outcome:** In under a minute, a shopper can answer: “What is this product made of, how does it score, what are **realistic swaps in this retailer’s assortment**, and how do **health vs. price** compare?”

---

## 4. MVP Retailers and “Store Context”

| Retailer   | MVP expectation |
|------------|-----------------|
| Costco     | Treat as **one merchant**; shelf alternatives are **same category / same warehouse assortment model** (exact in-aisle inventory matching is a stretch goal). |
| Fred Meyer | Use **Kroger-aligned** product identity where possible; “in this store” may be **banner + region** if store-level APIs are unavailable. |
| Walmart    | Prefer **Walmart item identifiers** where available; same category alternatives within Walmart assortment. |

**MVP honesty rule:** If the system cannot prove **same physical store** availability, the UI must say **“at Fred Meyer (your area)”** or **“at Walmart”** rather than implying a specific aisle without data.

---

## 5. Target User

- Primary: Health-conscious grocery shopper who already buys at Costco, Fred Meyer, or Walmart.
- Secondary: Household shopper comparing options for dependents (allergies, sugar limits, etc.) — support via **allergen flags** and **nutrient highlights**, not medical advice.

---

## 6. Core User Flows

### 6.1 Onboarding (minimal)

1. Choose **default retailer** (Costco / Fred Meyer / Walmart).
2. Optional: **ZIP or store selection** when data supports it (can be stubbed in MVP with retailer-only mode).

### 6.2 Product lookup (two methods — both required in MVP)

1. **Camera barcode scan** — UPC-A / EAN-13 where readable; graceful fallback when scan fails.
2. **Manual entry** — type **GTIN/UPC** digits and confirm; optional **text search** by product name within the selected retailer catalog **if** the MVP dataset supports search (otherwise manual GTIN only, clearly labeled).

### 6.3 Product detail (result of lookup)

For the resolved product, show:

- **Identity:** name, brand, package size, hero image (if available).
- **Contents:** ingredients list; **allergen callouts** when derivable from ingredients or structured allergen fields.
- **Nutrition summary:** serving-based key facts (calories, saturated fat, sodium, added sugars, fiber, protein — tune to MVP screen space).
- **Health interpretation (non-clinical):** short plain-language bullets (e.g., “high sodium for a snack,” “good fiber vs. category median”) — must avoid disease claims.
- **Score:** one **0–100 HealthFirst score** with **one-line rationale** and **expandable detail** (which inputs moved the score)—competitive parity with **methodology** link (see §2.3).
- **Alternatives block** (same retailer context as §4):
  - **Best health** — highest score among comparable candidates.
  - **Balanced** — best score among candidates **within a configurable price band** vs. anchor (e.g., ±20% of anchor price when price exists).
  - **Cheapest** — lowest unit price among a **minimum quality floor** (e.g., score ≥ floor, or “no floor” with explicit warning) — product must define the rule in config.

If fewer than three alternatives exist, show available cards and explain gaps (“Not enough comparable items in catalog”).

### 6.4 Compare (stretch within MVP if time allows)

Side-by-side **two products** max: score, price/unit, sodium/sugar/fiber deltas. If cut, keep deep single-product view only.

### 6.5 Trust and feedback (MVP-light, competitor-informed)

- **Methodology** entry in settings or product screen footer (what the score is and is not).
- **Report a data issue** — minimal: structured form or `mailto:` with GTIN, retailer, and optional photo **not** stored server-side without consent; can be Phase 1.1 if time-constrained, but spec recommends **stub UI** in MVP for credibility.

---

## 7. Scoring — Product Rules (MVP)

**Inputs (prioritized):**

1. Nutrients per serving (FDA-style panel when available).
2. Ingredients quality heuristics (ultra-processed proxies, sweeteners, fats types — **transparent rule list** in app or settings).
3. Positive signals (whole food ingredients, fiber, protein vs. category).

**Outputs:**

- Integer **0–100** score + **category-relative** note (e.g., “vs. other crackers at Walmart”).
- **Version** the scoring model in-app (`ScoringModel v1`) so data and UX can evolve without confusing users.

**Guardrails:**

- No diagnosis, treatment, or “cures” language.
- All interpretive text labeled as **general wellness information**, not medical advice.

**Competitive note:** Many users compare scores across apps; HealthFirst should **never imply** compatibility with Nutri-Score, Fooducate grades, or Yuka scores—only explain **our** model.

---

## 8. Data Sourcing Strategy (MVP)

**Principle:** Ship with a **curated catalog** per retailer plus **open/global product facts** keyed by GTIN, merged server-side.

**Recommended approach (implementation-flexible):**

1. **Canonical product facts** — GTIN-centric records: ingredients, nutrition, images from **licensed or permissible** databases (e.g., commercial nutrition APIs, retailer developer APIs, partner feeds, or **Open Food Facts** where license and quality gates are met). Exact vendors are an engineering spike, not locked here.
2. **Retailer assortment & price** — per MVP retailer:
   - Use **official APIs** where available and compliant.
   - Where APIs lack item-level health adjacency, maintain a **static “MVP basket”** (hundreds to low thousands of SKUs per retailer) generated from periodic exports or approved datasets so demos and tests are stable.
3. **Category for alternatives** — store a **taxonomy** (e.g., “crackers,” “plant milks”) on each SKU; alternatives chosen **same leaf category** first, then parent category if sparse.

**Acceptance for MVP demo:** Given a GTIN in the seed set for the selected retailer, the app returns full detail + three alternative slots populated according to §6.3 rules.

---

## 9. System Architecture (high level)

- **iOS client:** SwiftUI; barcode via AVFoundation or VisionKit; networking to backend.
- **Backend (recommended):** Small **Product API** + **catalog database** + **scoring service** (so model updates do not require app release for hotfixes).
- **Caching:** Local cache of last N products for offline re-read of already-fetched items.
- **Auth:** Optional for MVP; **no account** is acceptable if all data is non-personal. If accounts are added later, persist preferences and history.

---

## 10. Non-Goals (MVP)

- Real-time inventory and **exact** “in this building right now” guarantees.
- Pharmacy / supplement clinical guidance.
- Full meal planning, recipes, or social features.
- Android (explicitly out of MVP unless scope changes).
- **Parity** with apps that score **cosmetics** or **household cleaners** (different competitor set and liability profile).

---

## 11. Privacy and Compliance

- Camera used **only** for barcode scanning; no photo retention of shelves in MVP.
- Nutrition content is **factual** where sourced from panels; **interpretation** is algorithmic and disclosed.
- Respect retailer **Terms of Use** for any scraped or API-fed data; prefer contractual or public APIs.

---

## 12. Quality Bar and Test Plan (MVP)

- **Golden dataset:** ~30 GTINs × 3 retailers covering edge cases (missing image, missing sugar line, duplicate sizes, private label).
- **Unit tests:** scoring function with fixed fixtures; alternative picker rules.
- **UI tests:** scan → detail flow with mocked API; manual entry flow.
- **Competitive UX checks:** time-to-insight vs. a simple scan app; clarity of **retailer scope** on alternatives; presence of **methodology** copy.

---

## 13. Open Questions (resolve early in development)

1. Legal review of **health scoring** copy and disclaimers for App Store.
2. **Unit price** normalization (per 100g vs. per serving) for fair “cheapest” comparisons.
3. Minimum **category depth** before showing “balanced” and “cheapest” fairly.
4. Whether **name search** ships in MVP or phase 1.1.
5. Whether to display **NOVA** or **Nutri-Score** as **informational** (not HealthFirst score) when sourced—legal/display rules per territory.

---

## 14. Milestone Suggestion

| Milestone | Deliverable |
|-----------|-------------|
| M0 | Monorepo / iOS app shell + mocked Product API + scoring stub on fixtures. |
| M1 | Barcode + manual GTIN + product detail UI wired to staging API. |
| M2 | Seed catalogs for three retailers + alternative recommendation engine v1. |
| M3 | Polish, disclaimers, methodology screen, TestFlight, golden dataset QA. |

---

## 15. Glossary

- **GTIN** — Global Trade Item Number (includes UPC-12 as GTIN-12).
- **Anchor product** — The item the user scanned or entered.
- **Assortment** — Set of sellable SKUs represented for a retailer in the HealthFirst catalog.

---

## Appendix A — Brainstorming design synthesis (superpowers)

This appendix records **execution-oriented design decisions** so the spec can drive an implementation plan without ad hoc interpretation. It does not change §1–§15 unless those sections are updated explicitly in a future revision.

### A.1 Project context (locked)

- **Workspace state:** Product specification only; no iOS target or backend committed yet.
- **North star:** Retailer-scoped product truth + **three alternative cards** + **versioned** health score + **trust** surfaces (methodology, honest availability copy).

### A.2 MVP delivery approaches (pick one for the first sprint)

| Approach | Summary | Pros | Cons |
|----------|---------|------|------|
| **1 — Backend-first** | Stand up catalog DB, merge pipeline, scoring service, and HTTP API before substantial iOS UI. | Data model and alternative logic are **source of truth** early; fewer iOS refactors. | Slower time to **demoable** UI; needs discipline to avoid over-engineering. |
| **2 — iOS-first (fixtures)** | SwiftUI flows powered by **bundled JSON** or local mock server; backend later. | Fast **TestFlight-ready** shell; great for UX iteration. | Risk of **throwaway** merge/scoring code if shapes drift. |
| **3 — Hybrid (recommended)** | **Contract-first** product API (frozen JSON shapes) + minimal real or mock server + iOS client built against the contract from week one; scoring in a **shared package** (Swift PM) *or* server-only with identical golden vectors. | Catches integration mismatches early; allows parallel work. | Slightly higher **day-zero** setup cost. |

**Recommendation:** **Approach 3 (Hybrid)** — define the `ProductDetail` response schema first (see §A.4), implement server with seed data, and keep **golden scoring vectors** in repo for CI.

### A.3 System decomposition (components)

| Unit | Responsibility | Depends on |
|------|----------------|------------|
| **iOS Shell** | Retailer selection, scan/manual entry, navigation, cache of last N responses | Product API contract |
| **Barcode module** | Camera session, symbology decode, manual GTIN validation | OS camera APIs |
| **Product API** | Resolve `(retailer_id, gtin)` → merged product + alternatives + scoring metadata | Catalog store, merge rules |
| **Catalog store** | Retailer assortment rows (SKU, price, unit, category id, optional store/region) + GTIN join keys | Ingest jobs / seed files |
| **Facts merge** | Join global GTIN facts (nutrition, ingredients, images) with retailer row | External/licensed feeds, OFF where allowed |
| **Scoring engine** | Deterministic `ScoringModel v1` from structured inputs | Facts + category baselines |
| **Alternative picker** | Same-category candidate set → three slots per §6.3 rules + explainability strings | Catalog + scores + prices |

Each unit should be testable **without** the full stack (fixtures at boundaries).

### A.4 Data flow (happy path)

1. User selects **retailer context** (default + optional ZIP/store when supported).
2. User scans or enters **GTIN** → client **normalizes** (pad UPC-12, validate check digit when feasible).
3. Client `GET /v1/retailers/{retailer_id}/products/{gtin}` with optional `region` or `store_id` query params when implemented.
4. Server: resolve retailer SKU → merge facts → compute score → select alternatives → return **single DTO** (anchor + alternatives + disclaimers + `scoring_model_version`).
5. Client renders product + three cards; caches response for offline **re-read**.

### A.5 API contract sketch (non-binding names; binding shape)

**Resource:** `GET /v1/retailers/{retailer_id}/products/{gtin}`

**Response (conceptual):** `anchor` (identity, nutrition, ingredients, flags), `score` (value 0–100, rationale, breakdown refs), `alternatives` (0–3 slots: `best_health`, `balanced`, `cheapest` — each nullable with `reason_if_empty`), `context` (human string for availability scope), `scoring_model_version`, `data_freshness` or `sources` summary.

**Errors:** `404` unknown GTIN or not in retailer catalog; `422` invalid GTIN format; `503` upstream feed failure with **retry** hint. Client maps each to a **single** friendly screen + secondary action (switch retailer, manual search, try again).

### A.6 Error and edge-case UX (MVP)

| Condition | User-facing behavior |
|-----------|----------------------|
| Unknown / not in seed catalog | Clear “We don’t have this item **for this retailer** yet” + suggest other retailer or manual check later; never fake data. |
| Partial nutrition | Show “Partial facts”; score uses available inputs and states **confidence** or missing drivers in expandable detail. |
| No price for balanced/cheapest | Fall back to “price unknown” copy; **balanced** may use score-only band or hide with reason. |
| Sparse category | Show fewer alternative cards + **why** (§6.3). |
| Offline | If cached, show stale banner; if not cached, explain offline limitation. |

### A.7 Testing strategy (beyond §12)

- **Contract tests:** JSON schema or snapshot tests on API responses for golden GTINs.
- **Scoring regression:** identical vectors on iOS (if local) and server.
- **Alternative picker property tests:** small generated catalogs to assert invariants (e.g., balanced never exceeds price band when prices exist).

### A.8 Spec self-review (brainstorming gate)

- **Placeholders:** None introduced as “TBD” without owner; vendor choice remains an explicit **spike** in §8 (acceptable).
- **Consistency:** Appendix assumes §6–§8; three-card logic unchanged.
- **Scope:** Single MVP vertical (scan → detail → alternatives); no new features added beyond **error UX** and **contract** clarity.
- **Ambiguity reduced:** Hybrid approach and DTO boundary reduce parallel interpretation.

---

*End of MVP specification v0.3*
