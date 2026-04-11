import Foundation

enum Retailer: String, CaseIterable, Identifiable {
    case costco
    case fredMeyer
    case walmart

    var id: String { rawValue }

    var title: String {
        switch self {
        case .costco: "Costco"
        case .fredMeyer: "Fred Meyer"
        case .walmart: "Walmart"
        }
    }

    var symbolName: String {
        switch self {
        case .costco: "cart.fill"
        case .fredMeyer: "leaf.fill"
        case .walmart: "building.2.fill"
        }
    }

    /// Path segment for the read-only product API (`src/server.ts`).
    var apiRetailerId: String {
        switch self {
        case .costco: "costco"
        case .fredMeyer: "fred_meyer"
        case .walmart: "walmart"
        }
    }

    /// Plain-language scope for alternatives and pricing (see `spec.md` §4 honesty rule).
    func alternativesFootnote() -> String {
        switch self {
        case .costco:
            "Alternatives are modeled for Costco warehouse-style assortment in your region, not a specific building."
        case .fredMeyer:
            "Alternatives are modeled for Fred Meyer (Kroger family) in your area when store-level data is unavailable."
        case .walmart:
            "Alternatives are modeled within Walmart’s online/catalog context for your area."
        }
    }
}
