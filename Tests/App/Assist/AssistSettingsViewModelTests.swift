import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The Assist settings model: it reads and saves the configuration in the database, fills in the
/// on-device speech languages from a stubbed probe, falls back to a supported language when the
/// stored one isn't, and names the selected voice.
///
/// `.sharedState`: the configuration lives in `Current.database`, which is swapped globally.
@Suite(.sharedState)
@MainActor
struct AssistSettingsViewModelTests {
    private static let locales = [Locale(identifier: "en-US"), Locale(identifier: "pt-BR")]

    private func speechLocales() -> SupportedSpeechLocales {
        SupportedSpeechLocales(probe: { Self.locales })
    }

    private func withConfiguration(
        _ configuration: AssistConfiguration,
        _ body: () async throws -> Void
    ) async throws {
        try await SettingsTestDatabase.with({ db in
            try configuration.insert(db)
        }) { _ in
            try await body()
        }
    }

    @Test func anUnsupportedLanguageFallsBackToTheFirstSupportedOne() async throws {
        try await withConfiguration(AssistConfiguration(
            enableOnDeviceSTT: true,
            onDeviceSTTLocaleIdentifier: "zz-ZZ"
        )) {
            let viewModel = AssistSettingsViewModel(speechLocales: speechLocales())

            await viewModel.loadSupportedSTTLocales()

            #expect(viewModel.supportedSTTLocales.map(\.identifier) == ["en-US", "pt-BR"])
            #expect(viewModel.configuration.onDeviceSTTLocaleIdentifier == "en-US")
            // The change is saved.
            #expect(AssistConfiguration.config.onDeviceSTTLocaleIdentifier == "en-US")
        }
    }

    @Test func aSupportedLanguageIsKept() async throws {
        try await withConfiguration(AssistConfiguration(
            enableOnDeviceSTT: true,
            onDeviceSTTLocaleIdentifier: "pt-BR"
        )) {
            let viewModel = AssistSettingsViewModel(speechLocales: speechLocales())

            await viewModel.loadSupportedSTTLocales()

            #expect(viewModel.configuration.onDeviceSTTLocaleIdentifier == "pt-BR")
        }
    }

    /// Nothing is picked while on-device transcription is off.
    @Test func noLanguageIsPickedWhileTranscriptionIsOff() async throws {
        try await withConfiguration(AssistConfiguration(enableOnDeviceSTT: false)) {
            let viewModel = AssistSettingsViewModel(speechLocales: speechLocales())

            await viewModel.loadSupportedSTTLocales()

            #expect(viewModel.configuration.onDeviceSTTLocaleIdentifier == nil)

            viewModel.configuration.enableOnDeviceSTT = true
            viewModel.selectDefaultSTTLocaleIfNeeded()
            #expect(viewModel.configuration.onDeviceSTTLocaleIdentifier == "en-US")
            #expect(AssistConfiguration.config.enableOnDeviceSTT)
        }
    }

    /// Without a chosen voice, or with one that is no longer installed, the default voice is named.
    @Test func theDefaultVoiceIsNamedWithoutAnInstalledChoice() async throws {
        try await withConfiguration(AssistConfiguration(onDeviceTTSVoiceIdentifier: "not.an.installed.voice")) {
            let viewModel = AssistSettingsViewModel(speechLocales: speechLocales())

            await viewModel.loadSelectedVoiceDisplayName()
            #expect(viewModel.selectedVoiceDisplayName == L10n.Assist.Settings.OnDeviceTts.defaultVoice)

            viewModel.configuration.onDeviceTTSVoiceIdentifier = nil
            await viewModel.loadSelectedVoiceDisplayName()
            #expect(viewModel.selectedVoiceDisplayName == L10n.Assist.Settings.OnDeviceTts.defaultVoice)
        }
    }

    /// An installed voice is named after itself.
    @Test func anInstalledVoiceIsNamed() async throws {
        let voice = try await #require(OnDeviceVoiceCatalog.voices().first)
        try await withConfiguration(AssistConfiguration(onDeviceTTSVoiceIdentifier: voice.identifier)) {
            let viewModel = AssistSettingsViewModel(speechLocales: speechLocales())

            await viewModel.loadSelectedVoiceDisplayName()

            #expect(viewModel.selectedVoiceDisplayName == voice.name)
        }
    }
}
