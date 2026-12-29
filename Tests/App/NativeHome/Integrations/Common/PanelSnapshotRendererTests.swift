#if os(iOS)
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing
import UIKit

@Suite(.serialized, .sharedState)
@MainActor
struct PanelSnapshotRendererTests {
    @Test(arguments: [UIUserInterfaceStyle.light, .dark])
    func keepsItsStyleWhenTheAppStylesItsWindows(style: UIUserInterfaceStyle) async throws {
        var drawnIn: ColorScheme?
        _ = await PanelSnapshotRenderer.image(
            of: ColorSchemeReader { drawnIn = $0 },
            style: style,
            size: CGSize(width: 10, height: 10),
            while: {
                FrontendThemeModeApplier.shared.apply()
                return false
            }
        )
        #expect(drawnIn == (style == .dark ? .dark : .light))
    }

    private struct ColorSchemeReader: View {
        let onChange: (ColorScheme) -> Void
        @Environment(\.colorScheme) private var colorScheme

        var body: some View {
            Color(.systemBackground)
                .onAppear { onChange(colorScheme) }
                .onChange(of: colorScheme) { onChange($0) }
        }
    }
}
#endif
