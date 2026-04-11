import SwiftUI

/// MVP onboarding shell: default retailer choice (Costco, Fred Meyer, Walmart) per repo `spec.md`.
struct ContentView: View {
    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("HealthFirst")
                    .font(.largeTitle.weight(.semibold))
                Text("Choose your default retailer to get started.")
                    .foregroundStyle(.secondary)
                retailerGrid
            }
            .padding()
            .navigationTitle("Welcome")
        }
    }

    private var retailerGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
            ForEach(Retailer.allCases) { retailer in
                Label(retailer.title, systemImage: retailer.symbolName)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .padding(.horizontal, 8)
                    .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
            }
        }
        .accessibilityIdentifier("retailerGrid")
    }
}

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
}

#Preview {
    ContentView()
}
