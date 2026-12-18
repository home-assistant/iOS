import HADesignSystem
import HADesignSystemGallery
import SwiftUI

/// The design system's components library, drawn in the appearance and theme picked from the
/// toolbar.
struct DemoRootView: View {
    @StateObject private var settings = DemoThemeSettings()

    var body: some View {
        NavigationStack {
            ComponentsLibraryView()
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        DemoThemeMenu(settings: settings)
                    }
                }
        }
        .environment(\.haThemePalette, settings.theme.palette)
        // Colours resolve through the theme when they are drawn, so a new theme rebuilds the tree
        // rather than leaving what is already on screen in the old one.
        .id(settings.theme)
        .preferredColorScheme(settings.appearance.colorScheme)
    }
}

#Preview {
    DemoRootView()
}
