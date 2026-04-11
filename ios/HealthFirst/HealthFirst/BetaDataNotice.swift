import SwiftUI
import UIKit

/// In-app labeling for TestFlight beta (honest data sourcing for preview vs on-device modes).
struct BetaDataNotice: View {
    private var usesRemoteRead: Bool { ProductApiConfiguration.usesRemoteRead }

    var body: some View {
        Text(
            usesRemoteRead
                ? "TestFlight beta — product facts load from HealthFirst preview servers (retailer-scoped seed catalog, not live inventory or broad retailer integrations)."
                : "TestFlight beta — on-device curated catalog only. Not live retailer inventory or APIs."
        )
        .font(.footnote)
        .foregroundStyle(.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 10))
        .accessibilityIdentifier("betaDataNotice")
    }
}
