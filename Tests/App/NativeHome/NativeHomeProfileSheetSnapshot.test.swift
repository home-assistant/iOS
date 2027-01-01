import HADashboardUIKit
@testable import HomeAssistant
import SharedTesting
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// The profile's sheet as it is drawn once the server has answered, with the button that closes it.
///
/// `.sharedState`: the profile reads the server from its own task, which sees the shared `Current`
/// the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeHomeProfileSheetSnapshotTests {
    init() {
        HAThemeStore.current = nil
    }

    @Test(arguments: [UIUserInterfaceStyle.light, .dark])
    func theProfileSheetHasItsCloseButton(style: UIUserInterfaceStyle) async {
        let stub = NativeHomeStubServer.install(reply: NativeHomeStubServer.homeReply(components: ["person"]))
        let viewModel = await stub.loadedViewModel()

        let image = await PanelSnapshotRenderer.image(
            of: NativeHomeProfileSheet(viewModel: viewModel)
                .nativeHomeEnvironment(viewModel)
                .environment(\.locale, Locale(identifier: "en_US")),
            style: style
        )

        assertSnapshot(
            of: image,
            as: .image(
                precision: defaultSnapshotPrecision,
                perceptualPrecision: defaultSnapshotPrecision,
                scale: PanelSnapshotRenderer.scale
            ),
            named: style == .light ? "light" : "dark",
            testName: "theProfileSheetHasItsCloseButton"
        )
    }
}
