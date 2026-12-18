import SFSafeSymbols
import SwiftUI

/// The toolbar menu that switches between light and dark mode and between the example themes.
struct DemoThemeMenu: View {
    @ObservedObject var settings: DemoThemeSettings

    var body: some View {
        Menu {
            Picker("Appearance", selection: $settings.appearance) {
                ForEach(DemoAppearance.allCases) { appearance in
                    Text(appearance.title).tag(appearance)
                }
            }
            Picker("Theme", selection: $settings.theme) {
                ForEach(DemoTheme.allCases) { theme in
                    Text(theme.title).tag(theme)
                }
            }
        } label: {
            Label("Theme", systemSymbol: .paintpalette)
        }
    }
}

#Preview {
    NavigationStack {
        Text("Components")
            .toolbar {
                DemoThemeMenu(settings: DemoThemeSettings())
            }
    }
}
