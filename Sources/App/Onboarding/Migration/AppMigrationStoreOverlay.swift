#if os(iOS)
import StoreKit
#endif
import SwiftUI

/// The new app's App Store page over the current screen. The native Mac app has no such overlay: its
/// buttons open the page in the App Store instead.
struct AppMigrationStoreOverlay: ViewModifier {
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        #if os(iOS)
        content.appStoreOverlay(isPresented: $isPresented) {
            SKOverlay.AppConfiguration(appIdentifier: AppMigrationAnnouncement.newAppStoreID, position: .bottom)
        }
        #else
        content
        #endif
    }
}

#Preview {
    Text(verbatim: "Home Assistant")
        .modifier(AppMigrationStoreOverlay(isPresented: .constant(false)))
}
