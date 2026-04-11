import SwiftUI

struct ManualProductLookupView: View {
    let retailer: Retailer
    @State private var rawInput = ""
    @State private var message: String?
    @State private var path = NavigationPath()
    @State private var isLoading = false

    private let catalog = MockCatalogService()

    var body: some View {
        NavigationStack(path: $path) {
            Form {
                Section {
                    TextField("Digits only", text: $rawInput)
                        .keyboardType(.numberPad)
                        .textContentType(.oneTimeCode)
                        .accessibilityIdentifier("gtinField")
                    Button("Look up") {
                        Task { await lookupTapped() }
                    }
                    .disabled(!canSubmit || isLoading)
                } footer: {
                    Text("Manual GTIN/UPC entry is required for MVP when search is unavailable (`spec.md` §6.2).")
                }

                if let message {
                    Section {
                        Text(message)
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle("Manual entry")
            .navigationDestination(for: ProductSummary.self) { product in
                ProductDetailView(retailer: retailer, product: product)
            }
        }
    }

    private var canSubmit: Bool {
        let digits = GTIN.normalizedDigits(rawInput)
        return GTIN.isPlausible(digits)
    }

    private func lookupTapped() async {
        let digits = GTIN.normalizedDigits(rawInput)
        guard GTIN.isPlausible(digits) else {
            message = "Enter between 8 and 14 digits."
            return
        }

        if ProductApiConfiguration.usesRemoteRead {
            isLoading = true
            defer { isLoading = false }
            do {
                let product = try await ProductAPIService.fetchProductSummary(
                    retailer: retailer,
                    gtinDigits: digits
                )
                message = nil
                path.append(product)
            } catch ProductApiClientError.httpError(let status, let code) {
                if status == 404 {
                    message =
                        "Product not found for \(retailer.title) in the preview catalog (\(code ?? "not_found")). Try GTIN 0000000001001 (Walmart seed) or confirm digits."
                } else {
                    message = "Preview server returned an error (HTTP \(status)). Try again later."
                }
            } catch ProductApiClientError.invalidBaseURL {
                message = "PRODUCT_API_BASE_URL is misconfigured in the app Info.plist."
            } catch {
                message =
                    "Could not reach the preview product API. Check network and PRODUCT_API_BASE_URL, or try again."
            }
            return
        }

        if let product = catalog.lookupProduct(retailer: retailer, gtinDigits: digits) {
            message = nil
            path.append(product)
        } else {
            message =
                "Product not found in the MVP seed catalog. Try demo GTIN \(MockCatalogService.demoGTIN), or confirm the code for \(retailer.title)."
        }
    }
}

struct ProductDetailView: View {
    let retailer: Retailer
    let product: ProductSummary
    @State private var scoreInputsExpanded = false

    var body: some View {
        List {
            Section("Product") {
                LabeledContent("Name", value: product.name)
                LabeledContent("Brand", value: product.brand)
                LabeledContent("Package", value: product.packageDescription)
                LabeledContent("GTIN", value: product.gtin)
            }

            Section {
                LabeledContent("Calories", value: "\(product.nutritionPerServing.calories)")
                LabeledContent("Saturated fat", value: Self.grams(product.nutritionPerServing.saturatedFatGrams))
                LabeledContent("Sodium", value: "\(product.nutritionPerServing.sodiumMg) mg")
                LabeledContent("Added sugars", value: Self.grams(product.nutritionPerServing.addedSugarsGrams))
                LabeledContent("Fiber", value: Self.grams(product.nutritionPerServing.fiberGrams))
                LabeledContent("Protein", value: Self.grams(product.nutritionPerServing.proteinGrams))
            } header: {
                Text("Nutrition (per serving)")
            } footer: {
                Text("Values mirror a typical FDA-style panel when available (`spec.md` §6.3).")
                    .foregroundStyle(.secondary)
            }

            Section("Contents") {
                Text(product.ingredientsSummary)
                if !product.allergenCallouts.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Allergens")
                            .font(.subheadline.weight(.semibold))
                        ForEach(product.allergenCallouts, id: \.self) { line in
                            Text(line)
                        }
                    }
                    .padding(.top, 4)
                }
            }

            Section {
                ForEach(product.interpretationBullets, id: \.self) { bullet in
                    Label(bullet, systemImage: "text.bubble")
                        .font(.subheadline)
                        .foregroundStyle(.primary)
                }
            } header: {
                Text("Health interpretation")
            } footer: {
                Text("General wellness information, not medical advice (`spec.md` §7).")
                    .foregroundStyle(.secondary)
            }

            Section {
                HStack(alignment: .firstTextBaseline, spacing: 12) {
                    Text("\(product.healthScore)")
                        .font(.system(size: 44, weight: .bold, design: .rounded))
                        .accessibilityIdentifier("healthScoreValue")
                    Text("/ 100")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                    Spacer(minLength: 0)
                    Text("ScoringModel v1")
                        .font(.caption.weight(.semibold))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(.quaternary, in: Capsule())
                        .accessibilityIdentifier("scoringModelBadge")
                }

                Text(product.scoreRationale)
                    .font(.body)

                DisclosureGroup(isExpanded: $scoreInputsExpanded) {
                    ForEach(product.scoreDrivers) { driver in
                        ScoreDriverRow(driver: driver)
                    }
                } label: {
                    Text("What moved the score")
                }
                .accessibilityIdentifier("scoreDriversDisclosure")

                NavigationLink("Scoring methodology") {
                    MethodologyView()
                }
            } header: {
                Text("HealthFirst score")
            } footer: {
                Text("Scores are not comparable to Nutri-Score, Yuka, Fooducate, or other apps—only this model (`spec.md` §7).")
                    .foregroundStyle(.secondary)
            }

            Section("Alternatives (\(retailer.title))") {
                Text(retailer.alternativesFootnote())
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                if product.alternatives.isEmpty {
                    Text("Not enough comparable items in catalog.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(product.alternatives) { alt in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(alt.titleLabel)
                                .font(.headline)
                            Text("\(alt.brand) · Score \(alt.healthScore)/100")
                                .font(.subheadline)
                            Text(alt.priceNote)
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
        }
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }

    private static func grams(_ value: Double) -> String {
        if value == floor(value) {
            return "\(Int(value)) g"
        }
        return String(format: "%.1f g", value)
    }
}

private struct ScoreDriverRow: View {
    let driver: ScoreDriver

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: driver.tilt.symbolName)
                    .foregroundStyle(driver.tilt.accentColor)
                    .imageScale(.medium)
                Text(driver.title)
                    .font(.subheadline.weight(.semibold))
            }
            Text(driver.explanation)
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(.vertical, 4)
    }
}

private extension ScoreDriverTilt {
    var symbolName: String {
        switch self {
        case .helps: "arrow.up.circle.fill"
        case .hurts: "arrow.down.circle.fill"
        case .neutral: "equal.circle.fill"
        }
    }

    var accentColor: Color {
        switch self {
        case .helps: .green
        case .hurts: .orange
        case .neutral: .secondary
        }
    }
}

private extension AlternativeCard {
    var titleLabel: String {
        switch kind {
        case .healthiest: "Best health"
        case .balanced: "Balanced"
        case .cheapest: "Lowest price"
        }
    }
}

struct MethodologyView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("ScoringModel v1")
                    .font(.title2.weight(.semibold))
                Text(
                    "HealthFirst uses a transparent, versioned model. Inputs emphasize nutrients per serving, ingredient quality heuristics, and category-relative context. This is not medical advice and scores are not comparable to Nutri-Score, Yuka, or Fooducate."
                )
                VStack(alignment: .leading, spacing: 8) {
                    Text("What tends to increase the score")
                        .font(.headline)
                    BulletLine("Higher fiber and protein vs. peers in the same retailer category.")
                    BulletLine("Shorter, less ultra-processed ingredient profiles where the rules can observe them.")
                }
                VStack(alignment: .leading, spacing: 8) {
                    Text("What tends to decrease the score")
                        .font(.headline)
                    BulletLine("High sodium, saturated fat, or added sugars vs. category baselines.")
                    BulletLine("Sweeteners, fats, and additive proxies flagged by the v1 heuristic list.")
                }
                Text("Guardrails: no disease treatment claims; interpretation stays in general wellness language (`spec.md` §7).")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Methodology")
    }
}

private struct BulletLine: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("•")
            Text(text)
                .font(.subheadline)
        }
    }
}
