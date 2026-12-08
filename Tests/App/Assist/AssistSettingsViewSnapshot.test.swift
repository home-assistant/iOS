@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

struct AssistSettingsViewSnapshotTests {
    @available(iOS 18, *)
    @MainActor @Test func settings() {
        assertLightDarkSnapshots(
            of: AssistSettingsView(),
            drawHierarchyInKeyWindow: true
        )
    }

    /// With both on-device engines on: the language picker and the voice row appear.
    /// `.sharedState`: the configuration is read from `Current.database`, swapped globally.
    @available(iOS 18, *)
    @MainActor @Test(.sharedState) func onDeviceEnginesOn() async throws {
        try await SettingsTestDatabase.with({ db in
            try AssistConfiguration(
                enableOnDeviceSTT: true,
                onDeviceSTTLocaleIdentifier: "pt-BR",
                enableOnDeviceTTS: true
            ).insert(db)
        }) { _ in
            let viewModel = AssistSettingsViewModel(speechLocales: SupportedSpeechLocales(probe: {
                [Locale(identifier: "en-US"), Locale(identifier: "pt-BR")]
            }))
            await viewModel.loadSupportedSTTLocales()
            assertLightDarkSnapshots(
                of: AssistSettingsView(viewModel: viewModel),
                drawHierarchyInKeyWindow: true
            )
        }
    }
}
