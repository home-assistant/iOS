#if os(tvOS)
import SwiftUI

/// The buttons of an entity's details, in rows of as many as there is room for.
struct TVEntityButtonsView: View {
    @EnvironmentObject private var context: DashboardContext

    let controls: [TVEntityControl]
    let entityId: String
    let tint: Color
    /// Which of the entity's controls has focus, by its id.
    let focus: FocusState<String?>.Binding

    private static let buttonsInRow = 4

    var body: some View {
        VStack(spacing: 30) {
            ForEach(rows, id: \.first?.id) { row in
                HStack(alignment: .top, spacing: 20) {
                    ForEach(row) { control in
                        if case let .button(icon, call, isOn) = control.kind {
                            TVRoundButton(icon: icon, label: control.label, tint: isOn ? tint : nil) {
                                context.run(call, entityId: entityId)
                            }
                            .focused(focus, equals: control.id)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .focusSection()
            }
        }
    }

    private var rows: [[TVEntityControl]] {
        stride(from: 0, to: controls.count, by: Self.buttonsInRow).map {
            Array(controls[$0 ..< min($0 + Self.buttonsInRow, controls.count)])
        }
    }
}

#Preview {
    @Previewable @FocusState var focus: String?
    TVEntityButtonsView(
        controls: [
            TVEntityControl(
                id: "power",
                label: "Turn off",
                kind: .button(icon: .powerIcon, call: .init(domain: .light, service: .turnOff), isOn: true)
            ),
        ],
        entityId: "light.ceiling",
        tint: .yellow,
        focus: $focus
    )
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
