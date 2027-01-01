import AVFoundation
import HADashboardUIKit
import SwiftUI

/// Tries a text-to-speech voice (`dialog-tts-try`), in a sheet under the system's bar: a sentence
/// to say, and a button that has the server speak it and plays what it made.
struct DashboardTextToSpeechTryPage<Host: DashboardVoiceHost>: View {
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject private var host: Host
    /// What was written; the example until then.
    @State private var written: String?
    @State private var isLoading = false
    @State private var failure: String?
    @State private var player: AVPlayer?
    private let engine: String
    private let language: String?
    private let voice: String?

    init(host: Host, engine: String, language: String?, voice: String?) {
        self.host = host
        self.engine = engine
        self.language = language
        self.voice = voice
    }

    /// The frontend's example sentence, which it has in a few languages; here in the page's.
    private var message: String {
        written ?? strings.tryMessageExample
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if let failure {
                    HAAlertView(failure, alertType: .warning)
                }
                HATextArea(
                    label: strings.tryMessage,
                    text: Binding(get: { message }, set: { written = $0 }),
                    placeholder: strings.tryMessagePlaceholder
                )
            }
            .padding(DesignSystem.Spaces.two)
        }
        .dashboardBottomButtons {
            HAProgressButton(strings.tryPlay, icon: .playCircleOutlineIcon, state: isLoading ? .inProgress : .idle) {
                Task { await play() }
            }
            .disabled(message.isEmpty || isLoading)
        }
        .navigationTitle(strings.tryHeader)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton()
            }
        }
        .onDisappear {
            player?.pause()
        }
    }

    private func play() async {
        isLoading = true
        failure = nil
        defer { isLoading = false }
        let request = VoiceServerRequest.textToSpeechURL(
            platform: engine,
            message: message,
            language: language,
            voice: voice
        )
        switch await host.voice(request) {
        case let .success(value):
            guard let path = value["path"]?.stringValue, let url = await host.serverURL(path) else {
                failure = strings.tryErrorPlaying
                return
            }
            let player = AVPlayer(url: url)
            self.player = player
            player.play()
        case let .failure(error):
            failure = [strings.tryUnableToLoad, error.message].compactMap { $0 }.joined(separator: " ")
        }
    }
}

#Preview {
    NavigationStack {
        DashboardTextToSpeechTryPage(
            host: DashboardVoicePreviewHost(),
            engine: "tts.piper",
            language: "en_US",
            voice: nil
        )
    }
}
