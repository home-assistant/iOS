import SwiftUI

/// See ``SwiftUICore/View/dashboardPageBackground(_:context:)``.
struct DashboardPageBackgroundModifier: ViewModifier {
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme
    /// The pictures being asked for, or that were and could not be had, are not in it.
    @State private var loaded: [String: DashboardPagePicture] = [:]
    /// Which pictures the image entities among them have now.
    @State private var versions: [String: String] = [:]

    let background: HADashboardBackground?
    let context: DashboardContext

    private struct Wanted: Equatable {
        let addresses: [String]
        let versions: [String: String]
    }

    func body(content: Content) -> some View {
        let page = page
        let addresses = page?.pictures ?? []
        content
            // What a page without any of it is drawn in follows the theme by itself, as it always has.
            .haPageBackground(page.map { page in HAPageBackground(page, picture: picture) } ?? .plain)
            .onReceive(DashboardPagePictures.versions(of: addresses, context: context)) { latest in
                if latest != versions {
                    versions = latest
                }
            }
            .task(id: Wanted(addresses: addresses, versions: versions)) {
                await load(addresses)
            }
    }

    /// `nil` for the plain page: no theme and no background.
    private var page: ThemePage? {
        let palette = palette ?? HAThemeStore.current
        guard palette != nil || background != nil else {
            return nil
        }
        let theme = DashboardThemePalettes.shared.theme(of: palette).theme(isDark: colorScheme == .dark)
        return ThemePage(theme: theme, background: background)
    }

    private func picture(at address: String) -> DashboardPagePicture? {
        loaded[address] ?? DashboardPagePictures.pictures(for: context).picture(at: address)
    }

    private func load(_ addresses: [String]) async {
        let pictures = DashboardPagePictures.pictures(for: context)
        for address in addresses {
            let picture = await pictures.load(address, context: context)
            guard !Task.isCancelled else {
                return
            }
            loaded[address] = picture
        }
        loaded = loaded.filter { addresses.contains($0.key) }
    }
}
