import HADashboardUIKit
import SwiftUI
import UIKit

/// The voice of Home Assistant Cloud's text-to-speech (`cloud-tts-pref`): the way to Assist's
/// settings, the language and the voice Cloud speaks in with a way to hear them, and what its
/// speech-to-text is.
///
/// The frontend's own form to try the voice on a media player or to make an automation of it is
/// not here: "Try" opens the same sheet as a pipeline's "Try voice", which plays on this device.
struct DashboardCloudTextToSpeechView<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @Environment(\.locale) private var locale
    @Environment(\.openURL) private var openURL
    @ObservedObject var host: Host
    let status: CloudStatus
    let onChange: () -> Void
    @State private var info: CloudTextToSpeechInfo?
    @State private var isSaving = false
    @State private var failure: String?
    @State private var isTrying = false
    @State private var hasCopied = false

    private enum Constants {
        static var voiceControl: URL? { URL(string: "https://www.home-assistant.io/voice_control/") }
        static var textToSpeech: URL? { URL(string: "https://support.nabucasa.com/hc/en-us/articles/25619386304541") }
        static var speechToText: URL? { URL(string: "https://support.nabucasa.com/hc/en-us/articles/29718084245149") }
        static var assistants: String { "/config/voice-assistants/assistants" }
        /// The engine Cloud's text-to-speech is asked by.
        static var engine: String { "cloud" }
    }

    private var voice: CloudVoice? {
        status.preferences.textToSpeechDefaultVoice
    }

    var body: some View {
        let cloud = strings.cloud
        Group {
            if let info {
                ScrollView {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                        assistCard
                        textToSpeechCard(info)
                        DashboardCloudCard(title: cloud.sttCardTitle) {
                            DashboardCloudParagraph(cloud.sttDescription)
                        } actions: {
                            linkButton(cloud.learnMore, Constants.speechToText)
                        }
                        HATipView(cloud.ttsTip)
                    }
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                DashboardSystemLoadingView(failure: nil)
            }
        }
        .task {
            info = await host
                .voice(.cloudTextToSpeechInfo, CloudTextToSpeechInfo.init(value:)) ?? CloudTextToSpeechInfo()
        }
        .onChange(of: status) { _ in
            isSaving = false
        }
        .dashboardCloudErrorAlert($failure, title: cloud.errorTitle, ok: cloud.ok)
        .sheet(isPresented: $isTrying) {
            NavigationStack {
                DashboardTextToSpeechTryPage(
                    host: host,
                    engine: Constants.engine,
                    language: voice?.language,
                    voice: voice?.voice
                )
            }
            .modifier(host.surroundings())
        }
    }

    private var assistCard: some View {
        let cloud = strings.cloud
        return DashboardCloudCard(title: cloud.assistCardTitle) {
            DashboardCloudParagraph(cloud.assistDescription)
        } actions: {
            linkButton(cloud.learnMore, Constants.voiceControl)
            DashboardVoiceLink(host: host, address: Constants.assistants) {
                Text(cloud.assistConfigure)
            }
            .buttonStyle(.haCompact())
        }
    }

    private func textToSpeechCard(_ info: CloudTextToSpeechInfo) -> some View {
        let cloud = strings.cloud
        let language = Binding<String>(
            get: { voice?.language ?? "" },
            set: { newValue in
                Task { await setLanguage(newValue, info: info) }
            }
        )
        let voiceId = Binding<String>(
            get: { voice?.voice ?? "" },
            set: { newValue in
                Task { await setVoice(newValue) }
            }
        )
        return DashboardCloudCard(title: cloud.ttsTitle) {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                HASelect(
                    label: cloud.ttsDefaultLanguage,
                    options: info.languages.map { HASelectOption(id: $0, title: languageName($0)) },
                    selection: language
                )
                HAInputHelperText(cloud.ttsDefaultLanguageDescription)
            }
            .disabled(isSaving)
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                HASelect(
                    label: cloud.ttsDefaultVoice,
                    options: info.voices(for: voice?.language ?? "").map { HASelectOption(id: $0.id, title: $0.name) },
                    selection: voiceId
                )
                HAInputHelperText(cloud.ttsDefaultVoiceDescription)
            }
            .disabled(isSaving)
            HStack(spacing: DesignSystem.Spaces.one) {
                HAListItemText(headline: cloud.ttsSelectedVoiceId, supportingText: voice?.voice)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Button {
                    UIPasteboard.general.string = voice?.voice
                    hasCopied = true
                } label: {
                    MaterialDesignIconsImage(icon: hasCopied ? .checkIcon : .contentCopyIcon, size: 24)
                }
                .buttonStyle(.plain)
                .accessibilityLabel(cloud.ttsCopyVoiceId)
            }
        } actions: {
            linkButton(cloud.learnMore, Constants.textToSpeech)
            Button(cloud.ttsTry) {
                isTrying = true
            }
            .buttonStyle(.haCompact())
            .disabled(voice == nil)
        }
    }

    private func linkButton(_ title: String, _ url: URL?) -> some View {
        Button(title) {
            if let url {
                openURL(url)
            }
        }
        .buttonStyle(.haCompact(.brand, appearance: .plain))
    }

    /// A language by its name in the user's language, as the frontend's language picker writes it.
    private func languageName(_ language: String) -> String {
        locale.localizedString(forIdentifier: language) ?? language
    }

    /// Changes the language (`_handleLanguageChange`): the voice stays when it speaks the new
    /// language too, else the language's first voice takes its place.
    private func setLanguage(_ language: String, info: CloudTextToSpeechInfo) async {
        guard language != voice?.language, let newVoice = info.voice(for: language, keeping: voice?.voice) else {
            return
        }
        await save(newVoice, failurePrefix: strings.cloud.ttsUnableToSaveLanguage)
    }

    private func setVoice(_ voiceId: String) async {
        guard let language = voice?.language, !voiceId.isEmpty, voiceId != voice?.voice else {
            return
        }
        await save(CloudVoice(language: language, voice: voiceId), failurePrefix: strings.cloud.ttsUnableToSaveVoice)
    }

    private func save(_ newVoice: CloudVoice, failurePrefix: String) async {
        isSaving = true
        hasCopied = false
        let change = CloudPreferencesChange(textToSpeechDefaultVoice: newVoice)
        if case let .failure(error) = await host.voice(.updateCloudPreferences(change)) {
            isSaving = false
            failure = [failurePrefix, error.message].compactMap { $0 }.joined(separator: " ")
        } else {
            onChange()
            // Also when the status read next is the same, or cannot be read.
            isSaving = false
        }
    }
}

#Preview {
    NavigationStack {
        DashboardCloudTextToSpeechView(
            host: DashboardVoicePreviewHost(),
            status: CloudStatus(value: DashboardCloudPreviewFixtures.loggedIn),
            onChange: {}
        )
    }
    .environmentObject(DashboardVoicePreviewFixtures.context)
}
