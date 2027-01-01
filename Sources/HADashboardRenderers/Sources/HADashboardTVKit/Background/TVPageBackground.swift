#if os(tvOS)
import SwiftUI

/// Puts behind a page what the frontend has behind it: the view's own background or the dashboard's, else
/// the theme's, else the theme's page colour.
///
/// Pictures are out of focus at the top and darkened, whatever the theme: the page is read from across the room, and
/// they can be of
/// anything. What is written on the page itself is then light, see ``SwiftUICore/View/onPage()``.
struct TVPageBackground: ViewModifier {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @State private var loaded: [String: UIImage] = [:]

    /// The view's, or the dashboard's for a view that has none.
    let background: HADashboardBackground?

    /// How much of the light of a picture the black over it takes: enough for white text to be read on a
    /// picture that is white.
    static let dimming = 0.55

    func body(content: Content) -> some View {
        let page = ThemePage(theme: theme, background: background)
        let pictures = pictures(of: page)
        content
            .environment(\.tvIsOverPicture, !pictures.isEmpty)
            .background {
                ZStack {
                    Color(page.layers.isEmpty || !drawable(page, pictures).isEmpty ? page.color : page.fallbackColor)
                    Group {
                        if pictures.isEmpty {
                            TVBackgroundLayersView(layers: drawable(page, pictures), pictures: pictures)
                        } else {
                            TVBlurredBackgroundView(layers: drawable(page, pictures), pictures: pictures)
                                .equatable()
                        }
                    }
                    .opacity(page.opacity)
                    if !pictures.isEmpty {
                        Color.black
                            .opacity(Self.dimming)
                    }
                }
                .ignoresSafeArea()
                .accessibilityHidden(true)
            }
            .task(id: page.pictures) {
                await load(page.pictures)
            }
    }

    private func pictures(of page: ThemePage) -> [String: UIImage] {
        Dictionary(uniqueKeysWithValues: Set(page.pictures).compactMap { address in
            (loaded[address] ?? TVPagePictures.shared.picture(at: address, of: context)).map { (address, $0) }
        })
    }

    /// The layers there is something to draw of.
    private func drawable(_ page: ThemePage, _ pictures: [String: UIImage]) -> [ThemeBackgroundLayer] {
        page.layers.filter { layer in
            if case let .picture(address) = layer.content {
                return pictures[address] != nil
            }
            return true
        }
    }

    private func load(_ addresses: [String]) async {
        for address in addresses {
            let picture = await TVPagePictures.shared.load(address, of: context)
            guard !Task.isCancelled else {
                return
            }
            loaded[address] = picture
        }
        loaded = loaded.filter { addresses.contains($0.key) }
    }
}
#endif
