import SwiftUI

struct HomeView: View {
    @AppStorage(AppStorageKeys.defaultRetailerRaw) private var defaultRetailerRaw: String = ""

    private var retailer: Retailer {
        Retailer(rawValue: defaultRetailerRaw) ?? .costco
    }

    var body: some View {
        NavigationStack {
            List {
                Section("Store") {
                    LabeledContent("Default retailer") {
                        Text(retailer.title)
                    }
                    Text(retailer.alternativesFootnote())
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }

                Section("Product lookup") {
                    NavigationLink {
                        ManualProductLookupView(retailer: retailer)
                    } label: {
                        Label("Enter GTIN / UPC", systemImage: "keyboard")
                    }
                    Label("Scan barcode (next increment)", systemImage: "barcode.viewfinder")
                        .foregroundStyle(.secondary)
                }

                Section {
                    Button("Change retailer", role: .destructive) {
                        defaultRetailerRaw = ""
                    }
                }
            }
            .navigationTitle("HealthFirst")
        }
    }
}
