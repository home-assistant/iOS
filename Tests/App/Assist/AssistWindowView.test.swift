import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The Mac Assist window: its model holds the request it was opened for, and every new request
/// bumps the revision that makes the window build a fresh Assist session.
@MainActor
struct AssistWindowViewTests {
    @Test func eachRequestIsHeldAndBumpsTheRevision() {
        let model = AssistWindowModel()
        #expect(model.server == nil)
        #expect(model.revision == 0)

        model.configure(server: ServerFixture.standard, preferredPipelineId: "kitchen", autoStartRecording: true)
        #expect(model.server?.identifier == ServerFixture.standard.identifier)
        #expect(model.preferredPipelineId == "kitchen")
        #expect(model.autoStartRecording)
        #expect(model.revision == 1)

        model.configure(server: ServerFixture.standard, preferredPipelineId: "", autoStartRecording: false)
        #expect(model.preferredPipelineId.isEmpty)
        #expect(!model.autoStartRecording)
        #expect(model.revision == 2)
    }

    /// The window shows Assist for the server it was opened for. The fixture server has no URL, so
    /// the session it starts reaches nothing. `.sharedState`: the window reads the shared model.
    @Test(.sharedState) func theWindowShowsAssistForItsServer() {
        AssistWindowModel.shared.configure(
            server: ServerFixture.standard,
            preferredPipelineId: "",
            autoStartRecording: false
        )
        let controller = UIHostingController(rootView: AssistWindowView())

        let size = controller.sizeThatFits(in: CGSize(width: 390, height: 844))

        #expect(size.width > 0)
        #expect(size.height > 0)
    }
}
