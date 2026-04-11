import SwiftUI

enum AppStorageKeys {
    static let defaultRetailerRaw = "defaultRetailerRaw"
}

struct AppRootView: View {
    @AppStorage(AppStorageKeys.defaultRetailerRaw) private var defaultRetailerRaw: String = ""

    var body: some View {
        Group {
            if defaultRetailerRaw.isEmpty {
                ContentView()
            } else {
                HomeView()
            }
        }
    }
}
