import SwiftUI

/// The sheet that adds a timer to a timer list: how long, and a name if it is to have one. The
/// app's side of the frontend's `dialog-timer-list-create`.
struct DashboardTimerListCreateSheet: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    let entityId: String

    @State private var duration = HATimeComponents(minutes: 5)
    @State private var name = ""

    private var seconds: Int {
        duration.hours * 3600 + duration.minutes * 60 + duration.seconds
    }

    var body: some View {
        let strings = context.strings.timerList
        NavigationStack {
            ScrollView {
                VStack(spacing: DesignSystem.Spaces.two) {
                    HADurationInput(value: $duration, label: strings.duration, required: true)
                    HAInput(label: strings.name, text: $name)
                }
                .padding(DesignSystem.Spaces.two)
            }
            .navigationTitle(strings.addTimer)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.start) {
                        var data: [String: HADashboardValue] = ["duration": .object([
                            "hours": .number(Double(duration.hours)),
                            "minutes": .number(Double(duration.minutes)),
                            "seconds": .number(Double(duration.seconds)),
                        ])]
                        let name = name.trimmingCharacters(in: .whitespaces)
                        if !name.isEmpty {
                            data["name"] = .string(name)
                        }
                        context.perform(.performAction(TimerListService.createTimer.call(
                            entityId: entityId,
                            data: data
                        )))
                        dismiss()
                    }
                    .disabled(seconds == 0)
                }
            }
        }
        .haSoftTopEdge()
        .presentationDetents([.medium])
    }
}

#Preview {
    DashboardTimerListCreateSheet(entityId: "timer_list.kitchen")
        .environmentObject(DashboardPreviewFixtures.context)
}
