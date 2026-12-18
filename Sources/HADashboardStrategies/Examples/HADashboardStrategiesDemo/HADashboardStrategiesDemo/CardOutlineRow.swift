import HADashboardKit
import SwiftUI

/// One card of a generated view: its type and what it is about, the control it was given, and
/// whether it only shows on some screens.
struct CardOutlineRow: View {
    let card: HADashboardCard
    /// What a summary card says, for the cards that have something to say.
    let status: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            if card.type == "heading" {
                let heading = card.raw["heading"]?.stringValue ?? ""
                Text(heading.isEmpty ? "Spacer" : heading)
                    .font(heading.isEmpty ? .body.italic() : .headline)
                    .foregroundStyle(heading.isEmpty ? .secondary : .primary)
            } else {
                HStack(alignment: .firstTextBaseline) {
                    Text(card.type)
                        .font(.callout.monospaced())
                    Spacer()
                    Text(card.entityId ?? card.raw["area"]?.stringValue ?? card.raw["summary"]?.stringValue ?? "")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                }
            }
            if let status {
                Text(status)
                    .font(.footnote)
                    .foregroundStyle(.tint)
            }
            if !details.isEmpty {
                Text(details)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
    }

    /// The control the card was given, its badges, and whether it is conditional.
    private var details: String {
        let features = (card.raw["features"]?.arrayValue ?? []).compactMap { $0["type"]?.stringValue }
        let badges = card.raw["badges"]?.arrayValue?.count ?? 0
        return [
            features.isEmpty ? nil : "Control: \(features.joined(separator: ", "))",
            badges == 0 ? nil : "\(badges) badges",
            card.visibility.isEmpty ? nil : "Conditional",
        ].compactMap { $0 }.joined(separator: " · ")
    }
}

#Preview {
    List {
        CardOutlineRow(card: HADashboardParser.card(from: ["type": "heading", "heading": "Living room"]), status: nil)
        CardOutlineRow(
            card: HADashboardParser.card(from: [
                "type": "tile",
                "entity": "light.kitchen",
                "features": [["type": "light-brightness"]],
            ]),
            status: nil
        )
        CardOutlineRow(card: HADashboardParser.card(from: ["type": "home-summary", "summary": "light"]), status: "2 on")
    }
}
