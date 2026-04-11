import SwiftUI

/// MVP onboarding: default retailer choice (Costco, Fred Meyer, Walmart) per repo `spec.md` §6.1.
struct ContentView: View {
    @AppStorage(AppStorageKeys.defaultRetailerRaw) private var defaultRetailerRaw: String = ""

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("HealthFirst")
                    .font(.largeTitle.weight(.semibold))
                Text("Choose your default retailer to get started.")
                    .foregroundStyle(.secondary)
                BetaDataNotice()
                retailerGrid
            }
            .padding()
            .navigationTitle("Welcome")
        }
    }

    private var retailerGrid: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 12)], spacing: 12) {
            ForEach(Retailer.allCases) { retailer in
                Button {
                    defaultRetailerRaw = retailer.rawValue
                } label: {
                    Label(retailer.title, systemImage: retailer.symbolName)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .padding(.horizontal, 8)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 12))
                }
                .buttonStyle(.plain)
                .accessibilityIdentifier("retailerButton.\(retailer.rawValue)")
            }
        }
        .accessibilityIdentifier("retailerGrid")
    }
}

#Preview {
    ContentView()
}
