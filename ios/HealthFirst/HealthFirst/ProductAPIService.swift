import Foundation

enum ProductApiConfiguration: Sendable {
    /// When non-empty, manual product lookup uses `GET /v1/retailers/{id}/products/{gtin}` on this host (see repo `src/server.ts`).
    static var productApiBaseURL: URL? {
        guard let raw = Bundle.main.object(forInfoDictionaryKey: "PRODUCT_API_BASE_URL") as? String else {
            return nil
        }
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let url = URL(string: trimmed) else { return nil }
        return url
    }

    static var usesRemoteRead: Bool { productApiBaseURL != nil }
}

enum ProductApiClientError: Error, Equatable {
    case invalidBaseURL
    case invalidResponse
    case httpError(status: Int, code: String?)
    case decodingFailed
}

// MARK: - DTOs (mirror `src/types.ts` ProductDetailResponse)

private struct NutritionFactsDTO: Decodable {
    let servingSizeG: Double?
    let calories: Int?
    let saturatedFatG: Double?
    let sodiumMg: Int?
    let addedSugarsG: Double?
    let fiberG: Double?
    let proteinG: Double?
}

private struct AnchorDTO: Decodable {
    let name: String
    let brand: String
    let categoryId: String
    let priceUsd: Double?
    let unitSizeG: Double
    let ingredients: String
    let allergens: [String]
    let nutrition: NutritionFactsDTO
    let imageUrl: String?
}

private struct ScoreBreakdownDTO: Decodable {
    let nutrientComponent: Double
    let ingredientPenalty: Double
    let positiveBonus: Double
    let notes: [String]
}

private struct ScoreDTO: Decodable {
    let value: Double
    let rationale: String
    let breakdown: ScoreBreakdownDTO
    let scoringModelVersion: String
}

private struct AlternativeCardDTO: Decodable {
    let slot: String
    let gtin: String
    let name: String
    let brand: String
    let score: Double
    let priceUsd: Double?
    let unitPriceUsdPer100g: Double?
}

private struct AlternativeSlotDTO: Decodable {
    let card: AlternativeCardDTO?
    let reasonIfEmpty: String?
    let reasonIfEmptyCode: String?
}

private struct RemoteAlternativesDTO: Decodable {
    let bestHealth: AlternativeSlotDTO
    let balanced: AlternativeSlotDTO
    let cheapest: AlternativeSlotDTO

    enum CodingKeys: String, CodingKey {
        case bestHealth = "best_health"
        case balanced
        case cheapest
    }
}

private struct ProductDetailDTO: Decodable {
    let retailerId: String
    let gtin: String
    let context: String
    let scoringModelVersion: String
    let anchor: AnchorDTO
    let score: ScoreDTO
    let alternatives: RemoteAlternativesDTO
}

private struct ApiErrorBodyDTO: Decodable {
    let error: String?
}

enum ProductAPIService: Sendable {
    static func fetchProductSummary(retailer: Retailer, gtinDigits: String) async throws -> ProductSummary {
        guard let base = ProductApiConfiguration.productApiBaseURL else {
            throw ProductApiClientError.invalidBaseURL
        }
        let path =
            "v1/retailers/\(retailer.apiRetailerId)/products/\(gtinDigits.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? gtinDigits)"
        guard let url = URL(string: path, relativeTo: base) else {
            throw ProductApiClientError.invalidBaseURL
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw ProductApiClientError.invalidResponse
        }
        guard (200 ... 299).contains(http.statusCode) else {
            let code = (try? JSONDecoder().decode(ApiErrorBodyDTO.self, from: data))?.error
            throw ProductApiClientError.httpError(status: http.statusCode, code: code)
        }

        let decoder = JSONDecoder()
        let dto: ProductDetailDTO
        do {
            dto = try decoder.decode(ProductDetailDTO.self, from: data)
        } catch {
            throw ProductApiClientError.decodingFailed
        }
        return mapToSummary(dto: dto, retailerContext: dto.context)
    }

    /// Exposed for unit tests (decode + map without network).
    static func summary(fromProductApiJSON data: Data) throws -> ProductSummary {
        let dto = try JSONDecoder().decode(ProductDetailDTO.self, from: data)
        return mapToSummary(dto: dto, retailerContext: dto.context)
    }

    private static func mapToSummary(dto: ProductDetailDTO, retailerContext: String) -> ProductSummary {
        let n = dto.anchor.nutrition
        let nutrition = NutritionPerServing(
            calories: n.calories ?? 0,
            saturatedFatGrams: n.saturatedFatG ?? 0,
            sodiumMg: n.sodiumMg ?? 0,
            addedSugarsGrams: n.addedSugarsG ?? 0,
            fiberGrams: n.fiberG ?? 0,
            proteinGrams: n.proteinG ?? 0
        )

        let bullets: [String]
        if !dto.score.breakdown.notes.isEmpty {
            bullets = Array(dto.score.breakdown.notes.prefix(4))
        } else {
            bullets = [dto.score.rationale, retailerContext]
        }

        let drivers = dto.score.breakdown.notes.enumerated().map { index, note in
            ScoreDriver(
                key: "note_\(index)",
                title: Self.driverTitle(from: note),
                explanation: note,
                tilt: Self.driverTilt(for: note)
            )
        }

        let altCards = [
            mapAlternative(slot: .healthiest, slotDto: dto.alternatives.bestHealth),
            mapAlternative(slot: .balanced, slotDto: dto.alternatives.balanced),
            mapAlternative(slot: .cheapest, slotDto: dto.alternatives.cheapest),
        ].compactMap { $0 }

        let packageDescription: String
        if dto.anchor.unitSizeG > 0 {
            let grams = Int(dto.anchor.unitSizeG.rounded())
            packageDescription = "\(grams) g"
        } else {
            packageDescription = "—"
        }

        return ProductSummary(
            gtin: dto.gtin,
            name: dto.anchor.name,
            brand: dto.anchor.brand,
            packageDescription: packageDescription,
            healthScore: Int(dto.score.value.rounded()),
            scoreRationale: dto.score.rationale,
            scoreDrivers: drivers.isEmpty
                ? [
                    ScoreDriver(
                        key: "model",
                        title: "Scoring inputs",
                        explanation: dto.score.rationale,
                        tilt: .neutral
                    )
                ] : drivers,
            ingredientsSummary: dto.anchor.ingredients,
            allergenCallouts: dto.anchor.allergens,
            interpretationBullets: bullets,
            nutritionPerServing: nutrition,
            alternatives: altCards
        )
    }

    private static func mapAlternative(
        slot: AlternativeCard.Kind,
        slotDto: AlternativeSlotDTO,
    ) -> AlternativeCard? {
        guard let card = slotDto.card else { return nil }
        let priceNote = priceNote(for: card)
        return AlternativeCard(
            kind: slot,
            name: card.name,
            brand: card.brand,
            healthScore: Int(card.score.rounded()),
            priceNote: priceNote
        )
    }

    private static func priceNote(for card: AlternativeCardDTO) -> String {
        var parts: [String] = []
        if let unit = card.unitPriceUsdPer100g {
            parts.append(String(format: "~$%.2f / 100 g", unit))
        }
        if let p = card.priceUsd {
            parts.append(String(format: "List ~$%.2f", p))
        }
        if parts.isEmpty {
            return "Price not modeled for this card."
        }
        return parts.joined(separator: " · ")
    }

    private static func driverTitle(from note: String) -> String {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.count <= 42 { return trimmed }
        let idx = trimmed.index(trimmed.startIndex, offsetBy: 42)
        return String(trimmed[..<idx]).trimmingCharacters(in: .whitespaces) + "…"
    }

    private static func driverTilt(for note: String) -> ScoreDriverTilt {
        let lower = note.lowercased()
        if lower.contains("high ") || lower.contains("penalty") || lower.contains("contains hfcs")
            || lower.contains("elevated") || lower.contains("very high")
        {
            return .hurts
        }
        if lower.contains("good ") || lower.contains("lower ") || lower.contains("strong ")
            || lower.contains("whole grain") || lower.contains("organic")
        {
            return .helps
        }
        return .neutral
    }
}
