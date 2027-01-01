import AVFoundation
import HADashboardUIKit
import SwiftUI

/// A pipeline's run, stage by stage (`assist-render-pipeline-run`): what it started with and what
/// was said, then for each stage it went through how long it took and what it worked with, the
/// error under the stage it stopped at, the spoken answer to play, and the events as they came.
struct DashboardPipelineRunView<Host: DashboardVoiceHost>: View {
    @Environment(\.haRadii) private var radii
    @Environment(\.haTextColors) private var textColors
    @Environment(\.dashboardVoiceStrings) private var strings
    @ObservedObject var host: Host
    let run: PipelineRun
    @State private var player: AVPlayer?
    @State private var showsRaw = false

    private static var stages: [PipelineRunStage] {
        [.wakeWord, .speechToText, .intent, .textToSpeech]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            HAGroupedList {
                HAListItemValue(label: strings.debugRun, value: run.stage.rawValue)
                ForEach(["pipeline", "language"], id: \.self) { key in
                    HAListItemValue(label: strings.debugField(key), value: run.run[key]?.stringValue ?? "")
                }
            }
            ForEach(Array(run.messages.enumerated()), id: \.offset) { _, message in
                Text(message.text)
                    .haFont(.system(size: 14))
                    .padding(DesignSystem.Spaces.one)
                    .foregroundStyle(message.isFromUser ? Color.white : textColors.primary)
                    .background(
                        message.isFromUser ? Color.haPrimary : Color(uiColor: .secondarySystemFill),
                        in: RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.oneAndHalf))
                    )
                    .frame(maxWidth: .infinity, alignment: message.isFromUser ? .trailing : .leading)
            }
            error(under: .ready)
            ForEach(Self.stages, id: \.self) { stage in
                if run.hasStage(stage) {
                    HAGroupedList(header: strings.debugStage(stage)) {
                        HAListItemValue(label: strings.debugStage(stage), value: progress(of: stage))
                        ForEach(fields(of: stage), id: \.label) { field in
                            HAListItemValue(label: field.label, value: field.value)
                        }
                        if stage == .textToSpeech, let url = run.textToSpeechURL {
                            HAListItemButton(
                                headline: player == nil ? strings.debugPlayAudio : strings.debugStopAudio,
                                icon: player == nil ? .playIcon : .stopIcon,
                                endIcon: nil
                            ) {
                                Task { await togglePlaying(url) }
                            }
                        }
                    }
                }
                error(under: stage)
            }
            DisclosureGroup(strings.debugRaw, isExpanded: $showsRaw) {
                ScrollView(.horizontal) {
                    HACodeText(raw)
                }
            }
            .haFont(.system(size: 14))
        }
        .onReceive(NotificationCenter.default.publisher(for: AVPlayerItem.didPlayToEndTimeNotification)) { ended in
            if let player, ended.object as? AVPlayerItem === player.currentItem {
                self.player = nil
            }
        }
        .onDisappear {
            player?.pause()
        }
    }

    @ViewBuilder
    private func error(under stage: PipelineRunStage) -> some View {
        if run.hasError, run.lastStartedStage == stage {
            HAAlertView("\(run.errorMessage ?? "") (\(run.errorCode ?? ""))", alertType: .error)
        }
    }

    /// How a stage went (`renderProgress`): how long it took, that it failed, or that it still runs.
    private func progress(of stage: PipelineRunStage) -> String {
        guard run.hasStarted(stage) else {
            return ""
        }
        guard let duration = run.duration(of: stage) else {
            return run.hasError ? "❌" : "…"
        }
        let seconds = duration.formatted(.number.precision(.fractionLength(0 ... 2)))
        return "\(strings.debugSeconds(seconds)) ✅"
    }

    /// The fields of a stage the frontend lists, in its order, the ones the events did not give
    /// left out.
    private func fields(of stage: PipelineRunStage) -> [(label: String, value: String)] {
        guard let data = run.stages[stage] else {
            return []
        }
        var fields: [(key: String, value: String?)] = []
        switch stage {
        case .wakeWord:
            fields = [
                ("engine", data["engine"]?.stringValue),
                ("model", data["wake_word_output"]?["wake_word_id"]?.stringValue),
                ("timestamp", data["wake_word_output"]?["timestamp"]?.stringValue),
            ]
        case .speechToText:
            fields = [
                ("engine", data["engine"]?.stringValue),
                ("language", data["metadata"]?["language"]?.stringValue),
                ("output", data["stt_output"]?["text"]?.stringValue),
            ]
        case .intent:
            let response = data["intent_output"]?["response"]
            fields = [
                ("engine", data["engine"]?.stringValue),
                ("language", data["language"]?.stringValue),
                ("intent_input", data["intent_input"]?.stringValue),
                ("response_type", response?["response_type"]?.stringValue),
                ("processed_locally", data["processed_locally"]?.boolValue.map(String.init)),
            ]
            if response?["response_type"]?.stringValue == "error", let code = response?["data"]?["code"]?.stringValue {
                return fields.compactMap { field in field.value.map { (strings.debugField(field.key), $0) } }
                    + [(strings.debugErrorCode, code)]
            }
        case .textToSpeech:
            fields = [
                ("engine", data["engine"]?.stringValue),
                ("language", data["language"]?.stringValue),
                ("voice", data["voice"]?.stringValue),
                ("tts_input", data["tts_input"]?.stringValue),
            ]
        default:
            break
        }
        return fields.compactMap { field in field.value.map { (strings.debugField(field.key), $0) } }
    }

    /// The events as the server sent them, as JSON.
    private var raw: String {
        let events = run.events.map { event -> [String: Any] in
            ["type": event.rawType, "data": event.data.anyValue]
        }
        guard JSONSerialization.isValidJSONObject(events),
              let data = try? JSONSerialization.data(withJSONObject: events, options: [.prettyPrinted, .sortedKeys]) else {
            return ""
        }
        return String(decoding: data, as: UTF8.self)
    }

    private func togglePlaying(_ path: String) async {
        if let player {
            player.pause()
            self.player = nil
            return
        }
        guard let url = await host.serverURL(path) else {
            return
        }
        let player = AVPlayer(url: url)
        self.player = player
        player.play()
    }
}

#Preview {
    ScrollView {
        if let run = PipelineRun(
            events: PipelineRunEvent.list(from: ["events": DashboardVoicePreviewFixtures.runEvents("a")])
        ) {
            DashboardPipelineRunView(host: DashboardVoicePreviewHost(), run: run)
                .padding()
        }
    }
}
