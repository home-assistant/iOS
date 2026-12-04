@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// The Assist screen driven the way a person would, through its accessibility elements: the orb
/// and the keyboard button stop listening, and the gear opens the settings.
///
/// `.sharedState`: the screen registers with the shared `AssistSession` and observes the app's
/// Assist configuration.
@Suite(.sharedState)
@MainActor
struct AssistViewInteractionTests {
    private let recorder = MockAudioRecorder()
    private let service = MockAssistService()

    private func show(forcesVerticalBar: Bool = false) async -> (SwiftUIScreenDriver, AssistViewModel) {
        let viewModel = AssistViewModel(
            server: ServerFixture.standard,
            audioRecorder: recorder,
            audioPlayer: MockAudioPlayer(),
            assistService: service,
            autoStartRecording: false
        )
        let driver = await SwiftUIScreenDriver.show(
            AssistView(viewModel: viewModel, showCloseButton: true, forcesVerticalBar: forcesVerticalBar),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        return (driver, viewModel)
    }

    /// Tapping the orb while listening stops the recording.
    @Test func tappingTheOrbStopsListening() async {
        let (driver, viewModel) = await show()
        defer { driver.close() }
        viewModel.isRecording = true

        await #expect(driver.tapButton(titled: L10n.Assist.Button.Listening.title))

        #expect(!viewModel.isRecording)
        #expect(recorder.stopRecordingCalled)
        #expect(service.finishSendingAudioCalled)
    }

    /// The keyboard button stops listening so the request can be typed instead.
    @Test func theKeyboardButtonStopsListening() async {
        let (driver, viewModel) = await show(forcesVerticalBar: true)
        defer { driver.close() }
        viewModel.isRecording = true

        await #expect(driver.tapButton(titled: "Keyboard"))

        #expect(!viewModel.isRecording)
        #expect(recorder.stopRecordingCalled)
    }

    /// The gear opens the Assist settings.
    @Test func theGearOpensTheSettings() async {
        let (driver, _) = await show()
        defer { driver.close() }

        await #expect(driver.tapButton(titled: "Gear Shape, Filled"))

        await #expect(driver.waitUntil { driver.host.presentedViewController != nil })
        driver.host.presentedViewController?.dismiss(animated: false)
    }
}
