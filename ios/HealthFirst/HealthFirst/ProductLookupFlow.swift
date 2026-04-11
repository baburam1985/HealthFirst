import SwiftUI

struct ManualProductLookupView: View {
    let retailer: Retailer
    @State private var rawInput = ""
    @State private var message: String?
    @State private var path = NavigationPath()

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
                        lookupTapped()
                    }
                    .disabled(!canSubmit)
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

    private func lookupTapped() {
        let digits = GTIN.normalizedDigits(rawInput)
        guard GTIN.isPlausible(digits) else {
            message = "Enter between 8 and 14 digits."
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

    var body: some View {
        List {
            Section("Product") {
                LabeledContent("Name", value: product.name)
                LabeledContent("Brand", value: product.brand)
                LabeledContent("Package", value: product.packageDescription)
                LabeledContent("GTIN", value: product.gtin)
            }

            Section("Health interpretation") {
                Text("General wellness information, not medical advice.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                LabeledContent("HealthFirst score") {
                    Text("\(product.healthScore)/100")
                        .font(.title3.weight(.semibold))
                }
                Text(product.scoreRationale)
                NavigationLink("Scoring methodology") {
                    MethodologyView()
                }
            }

            Section("Contents") {
                Text(product.ingredientsSummary)
                Text(product.nutritionSummary)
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
            VStack(alignment: .leading, spacing: 12) {
                Text("ScoringModel v1")
                    .font(.title2.weight(.semibold))
                Text(
                    "HealthFirst uses a transparent, versioned model. Inputs emphasize nutrients per serving, ingredient quality heuristics, and category-relative context. This is not medical advice and scores are not comparable to Nutri-Score, Yuka, or Fooducate."
                )
                Text("Guardrails: no disease treatment claims; interpretation stays in general wellness language.")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding()
        }
        .navigationTitle("Methodology")
    }
}
