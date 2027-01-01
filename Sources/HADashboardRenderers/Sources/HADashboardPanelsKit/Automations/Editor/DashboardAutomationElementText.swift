import HADashboardUIKit
import SwiftUI

/// What the row of a trigger, condition or action says it does, on as many lines as that takes
/// (`ha-automation-row`): `HAListItemText` keeps its headline to one, which cuts most of them.
struct DashboardAutomationElementText: View {
    @Environment(\.haComponentStyle) private var style
    private let text: String
    private let note: String?

    init(_ text: String, note: String? = nil) {
        self.text = text
        self.note = note
    }

    var body: some View {
        VStack(alignment: .leading, spacing: .zero) {
            Text(text)
                .haFont(style.isPlatform ? .body : .system(size: 14))
                .haTextStyle(.primary)
            if let note {
                Text(note)
                    .haFont(style.isPlatform ? .footnote : .system(size: 12))
                    .haTextStyle(.secondary)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
    }
}

#Preview {
    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
        DashboardAutomationElementText(
            "If the time is after 6:00 AM and before 10:00 PM and the day is Saturday or Sunday"
        )
        DashboardAutomationElementText("When the sun sets", note: "Disabled")
    }
    .padding()
}
