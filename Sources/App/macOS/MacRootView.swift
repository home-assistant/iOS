#if os(macOS)
import SFSafeSymbols
import Shared
import SwiftUI

/// Shows the frontend of the server the user entered the address of, and asks for the address first.
/// It stands in for onboarding until the app's own runs on native macOS.
struct MacRootView: View {
    private static let defaultURLVariable = "HA_MAC_DEFAULT_URL"

    @AppStorage("mac.lastServerURL") private var savedAddress = ""
    @State private var loadedURL: URL?
    @State private var reloadRequests = 0

    var body: some View {
        // Not a `Group`, which would restore the server again each time what it shows changes.
        ZStack {
            if let loadedURL {
                MacWebView(url: loadedURL, reloadRequests: reloadRequests)
            } else {
                MacServerAddressView(address: savedAddress) { url in
                    savedAddress = url.absoluteString
                    loadedURL = url
                }
            }
        }
        .frame(minWidth: 720, minHeight: 520)
        .toolbar {
            if loadedURL != nil {
                ToolbarItem(placement: .navigation) {
                    Button {
                        loadedURL = nil
                    } label: {
                        Label(L10n.Onboarding.Permissions.back, systemSymbol: .chevronLeft)
                    }
                }
                ToolbarItem {
                    Button {
                        reloadRequests += 1
                    } label: {
                        Label(L10n.Menu.View.reloadPage, systemSymbol: .arrowClockwise)
                    }
                    .keyboardShortcut("r", modifiers: .command)
                }
            }
        }
        .onAppear {
            loadedURL = MacServerAddress.url(from: initialAddress)
        }
    }

    private var initialAddress: String {
        #if DEBUG
        ProcessInfo.processInfo.environment[Self.defaultURLVariable] ?? savedAddress
        #else
        savedAddress
        #endif
    }
}

#Preview {
    MacRootView()
}
#endif
