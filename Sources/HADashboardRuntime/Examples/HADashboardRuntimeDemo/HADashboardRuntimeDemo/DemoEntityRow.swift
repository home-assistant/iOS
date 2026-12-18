import SwiftUI

/// One entity as the rules read it: its name and where it is, its state, whether it is on, and
/// the theme variable its colour comes from first.
struct DemoEntityRow: View {
    let summary: EntitySummary

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline) {
                Text(summary.name)
                    .font(.body.weight(.medium))
                Spacer()
                Text(summary.state)
                    .foregroundStyle(summary.isActive ? .primary : .secondary)
            }
            Text([summary.id, summary.context].compactMap { $0 }.joined(separator: " · "))
                .font(.caption)
                .foregroundStyle(.secondary)
            if let variable = summary.colorVariables.first {
                Text(variable)
                    .font(.caption.monospaced())
                    .foregroundStyle(.secondary)
            }
        }
    }
}

#Preview {
    let model = DemoModel()
    List(model.entities) { summary in
        DemoEntityRow(summary: summary)
    }
}
