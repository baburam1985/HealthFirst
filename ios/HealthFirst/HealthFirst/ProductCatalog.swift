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

struct ProductSummary: Hashable, Identifiable {
    var id: String { gtin }
    var gtin: String
    var name: String
    var brand: String
    var packageDescription: String
    var healthScore: Int
    var scoreRationale: String
    var ingredientsSummary: String
    var nutritionSummary: String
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
            ingredientsSummary: "Whole grain wheat flour, sunflower oil, sea salt, yeast.",
            nutritionSummary: "Per serving: 130 kcal, 2g sat fat, 180mg sodium, 3g added sugars, 3g fiber, 2g protein.",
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
