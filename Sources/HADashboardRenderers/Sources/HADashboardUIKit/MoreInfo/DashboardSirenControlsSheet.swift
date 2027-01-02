import SwiftUI

/// What a siren can be set to before it sounds, in a sheet of its own over the siren's details:
/// the frontend's `ha-more-info-siren-advanced-controls` dialog, titled "More controls", with the
/// system's close button for the dialog's Close.
///
/// What is set is kept only while the sheet is open, as the frontend's dialog keeps it, and goes
/// with the next "Turn on".
struct DashboardSirenControlsSheet: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var tone = ""
    @State private var volume = ""
    @State private var duration = ""

    let entityId: String
    let controls: SirenControls

    var body: some View {
        let strings = context.strings
        NavigationStack {
            ScrollView {
                HAMoreInfoSirenControls(
                    tones: controls.tones.map { HASelectOption(id: $0.id, title: $0.name) },
                    tone: $tone,
                    volume: controls.setsVolume ? $volume : nil,
                    duration: controls.setsDuration ? $duration : nil,
                    labels: HAMoreInfoSirenControls.Labels(
                        tone: strings.sirenTone,
                        volume: strings.sirenVolume,
                        duration: strings.sirenDuration,
                        turnOn: strings.turnOn,
                        turnOff: strings.turnOff
                    ),
                    onTurnOn: turnOn,
                    onTurnOff: { context.callService(domain: .siren, service: .turnOff, entityId: entityId) }
                )
                .padding(DesignSystem.Spaces.three)
            }
            .haThemedText()
            .haDialogSurface()
            .haThemedNavigationTitle()
            .navigationTitle(strings.sirenMoreControls)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                        .tint(.primary)
                }
            }
        }
        .haSoftTopEdge()
        .presentationDetents([.medium, .large])
        .haDialogSheet()
    }

    /// `siren.turn_on` with what was set: the volume as a fraction, the duration in whole seconds.
    private func turnOn() {
        context.callService(
            domain: .siren,
            service: .turnOn,
            entityId: entityId,
            data: SirenControls.turnOnData(
                tone: tone.isEmpty ? nil : tone,
                volume: Double(volume).map { $0 / 100 },
                duration: Int(duration)
            )
        )
    }
}

#Preview {
    DashboardSirenControlsSheet(
        entityId: "siren.hallway",
        controls: SirenControls(
            tones: [.init(id: "fire", name: "Fire"), .init(id: "doorbell", name: "Doorbell")],
            setsVolume: true,
            setsDuration: true
        )
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
