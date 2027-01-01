#if os(tvOS)
import SwiftUI

/// What one line of a graph reads at a moment, written to be read from the sofa.
struct TVGraphReading: View {
    @Environment(\.dashboardTheme) private var theme

    let name: String
    /// The colour of its line. `nil` for a timeline, which has one for each state.
    let color: Color?
    let value: String?

    var body: some View {
        HStack(spacing: 16) {
            if let color {
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(color)
                    .frame(width: 26, height: 6)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 25))
                    .foregroundStyle(theme.color(.secondaryText))
                Text(value ?? "–")
                    .font(.system(size: 46, weight: .semibold).monospacedDigit())
                    .foregroundStyle(theme.color(.primaryText))
            }
            .lineLimit(1)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    TVGraphReading(name: "Living room", color: .blue, value: "21.4 °C")
        .padding(80)
}
#endif
