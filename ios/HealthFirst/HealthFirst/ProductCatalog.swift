import Foundation

struct AlternativeCard: Hashable, Identifiable {
    enum Kind: String, Hashable {
        case healthiest
        case balanced
        case cheapest
    }

    var id: Kind { kind }
    var kind: Kind
    var name: String
    var brand: String
    var healthScore: Int
    var priceNote: String
}

/// Key nutrients for the product detail nutrition table (`spec.md` §6.3).
struct NutritionPerServing: Hashable, Sendable {
    var calories: Int
    var saturatedFatGrams: Double
    var sodiumMg: Int
    var addedSugarsGrams: Double
    var fiberGrams: Double
    var proteinGrams: Double
}

enum ScoreDriverTilt: String, Hashable, Sendable {
    case helps
    case hurts
    case neutral
}

/// One line item explaining how an input moved the composite score (`spec.md` §6.3).
struct ScoreDriver: Hashable, Identifiable, Sendable {
    var id: String { key }
    var key: String
    var title: String
    var explanation: String
    var tilt: ScoreDriverTilt
}

struct ProductSummary: Hashable, Identifiable {
    var id: String { gtin }
    var gtin: String
    var name: String
    var brand: String
    var packageDescription: String
    var healthScore: Int
    var scoreRationale: String
    var scoreDrivers: [ScoreDriver]
    var ingredientsSummary: String
    var allergenCallouts: [String]
    var interpretationBullets: [String]
    var nutritionPerServing: NutritionPerServing
    var alternatives: [AlternativeCard]
}

/// Local seed catalog for MVP demos until the Product API exists (`spec.md` §8).
struct MockCatalogService: Sendable {
    /// Deterministic demo GTIN present for every MVP retailer in the seed set.
    static let demoGTIN = "0000000000012"

    func lookupProduct(retailer: Retailer, gtinDigits: String) -> ProductSummary? {
        guard gtinDigits == Self.demoGTIN else { return nil }

        let scope = retailer.title
        let altBaseName = "Comparable snack crackers"
        return ProductSummary(
            gtin: gtinDigits,
            name: "Demo whole grain crackers",
            brand: "HealthFirst Sample Co.",
            packageDescription: "12 oz box",
            healthScore: 72,
            scoreRationale: "Solid fiber vs. typical \(scope) crackers; sodium is moderate for the category.",
            scoreDrivers: [
                ScoreDriver(
                    key: "fiber",
                    title: "Fiber vs. category",
                    explanation:
                        "Whole grain base brings fiber above the median for snack crackers modeled for \(scope), which lifts the composite score.",
                    tilt: .helps
                ),
                ScoreDriver(
                    key: "sodium",
                    title: "Sodium load",
                    explanation:
                        "180mg per serving is moderate for a savory cracker—not a major penalty in ScoringModel v1, but it keeps the score out of the top decile.",
                    tilt: .neutral
                ),
                ScoreDriver(
                    key: "added_sugars",
                    title: "Added sugars",
                    explanation:
                        "3g added sugars per serving is higher than the lowest-sugar crackers in the same leaf category, which pulls the score down slightly.",
                    tilt: .hurts
                ),
                ScoreDriver(
                    key: "ingredients",
                    title: "Ingredient quality",
                    explanation:
                        "A short ingredient list without the ultra-processed proxies flagged in ScoringModel v1 reads as a positive signal.",
                    tilt: .helps
                )
            ],
            ingredientsSummary: "Whole grain wheat flour, sunflower oil, sea salt, yeast.",
            allergenCallouts: ["Contains: wheat."],
            interpretationBullets: [
                "Higher fiber than many comparable snack crackers in this retailer set.",
                "Sodium is moderate for a savory cracker—worth watching if your day is already salt-heavy.",
                "Added sugars are present but stay below typical dessert-snack levels."
            ],
            nutritionPerServing: NutritionPerServing(
                calories: 130,
                saturatedFatGrams: 2,
                sodiumMg: 180,
                addedSugarsGrams: 3,
                fiberGrams: 3,
                proteinGrams: 2
            ),
            alternatives: [
                AlternativeCard(
                    kind: .healthiest,
                    name: "\(altBaseName) — seeded low sodium",
                    brand: "Kirkland-style (sample)",
                    healthScore: 86,
                    priceNote: "Higher unit price vs. anchor"
                ),
                AlternativeCard(
                    kind: .balanced,
                    name: "\(altBaseName) — mid sodium, mid price",
                    brand: "Great Value-style (sample)",
                    healthScore: 74,
                    priceNote: "Within ±20% of anchor price (sample rule)"
                ),
                AlternativeCard(
                    kind: .cheapest,
                    name: "\(altBaseName) — value tier",
                    brand: "Private label (sample)",
                    healthScore: 61,
                    priceNote: "Lowest unit price with score above sample floor"
                )
            ]
        )
    }
}
