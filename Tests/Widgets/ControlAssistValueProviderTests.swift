@testable import HomeAssistant

import Shared
import Testing

/// The Assist control's value: the pipeline it was configured with, or a named placeholder until
/// one is picked, with the label the user typed.
struct ControlAssistValueProviderTests {
    @available(iOS 18, *)
    @Test func anUnconfiguredControlShowsThePlaceholderPipeline() async throws {
        let provider = ControlAssistValueProvider()
        let configuration = ControlAssistConfiguration()
        configuration.pipeline = nil
        configuration.displayText = nil

        let values = try await [
            provider.currentValue(configuration: configuration),
            provider.placeholder(for: configuration),
            provider.previewValue(configuration: configuration),
        ]
        for value in values {
            #expect(value.pipeline.id.isEmpty)
            #expect(value.pipeline.serverId.isEmpty)
            #expect(value.pipeline.name == L10n.Widgets.Controls.Assist.Pipeline.placeholder)
            #expect(value.displayText == nil)
        }
    }

    @available(iOS 18, *)
    @Test func aConfiguredControlShowsItsPipelineAndLabel() async throws {
        let provider = ControlAssistValueProvider()
        let configuration = ControlAssistConfiguration()
        configuration.pipeline = AssistPipelineEntity(id: "pipeline", serverId: "server", name: "Kitchen")
        configuration.displayText = "Ask"

        let values = try await [
            provider.currentValue(configuration: configuration),
            provider.placeholder(for: configuration),
            provider.previewValue(configuration: configuration),
        ]
        for value in values {
            #expect(value.pipeline.id == "pipeline")
            #expect(value.pipeline.name == "Kitchen")
            #expect(value.displayText == "Ask")
        }
    }
}
