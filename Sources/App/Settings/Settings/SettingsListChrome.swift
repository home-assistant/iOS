import Shared
import SwiftUI

/// What a list of the app's settings has around it on iOS: its title, the search field, the close
/// button on the first screen, and the alert for a page of Home Assistant's that has no native
/// version yet.
struct SettingsListChrome: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    let title: String
    /// Whether the list is the first screen of the sheet, which has the button that closes it.
    let isRoot: Bool
    @Binding var searchText: String
    /// The page of Home Assistant's that was asked for and has no native version yet.
    @Binding var unavailablePage: String?

    func body(content: Content) -> some View {
        content
            // A page of Home Assistant's that has no native version yet is said, as anywhere else
            // in the native home.
            .alert(
                L10n.NativeHome.Unsupported.title,
                isPresented: Binding(get: { unavailablePage != nil }, set: { if !$0 { unavailablePage = nil } }),
                presenting: unavailablePage
            ) { _ in
                Button(L10n.okLabel, role: .cancel) {}
            } message: { page in
                Text(L10n.NativeHome.Unsupported.feature(page))
            }
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: Text(L10n.Settings.Search.prompt)
            )
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if isRoot {
                    ToolbarItem(placement: .navigationBarLeading) {
                        if !Current.sceneManager.supportsMultipleScenes || !Current.isCatalyst {
                            CloseButton {
                                dismiss()
                            }
                        }
                    }
                }
            }
    }
}

#Preview {
    NavigationStack {
        List {
            Text(verbatim: "General")
        }
        .modifier(SettingsListChrome(
            title: "Settings",
            isRoot: true,
            searchText: .constant(""),
            unavailablePage: .constant(nil)
        ))
    }
}
