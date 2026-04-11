import SwiftUI

/// In-app labeling for TestFlight beta: on-device curated catalog only (no live retailer APIs).
struct BetaDataNotice: View {
    var body: some View {
        Text(
            "TestFlight beta — on-device curated catalog only. Not live retailer inventory or APIs."
        )
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
        .accessibilityIdentifier("betaDataNotice")
    }
}
