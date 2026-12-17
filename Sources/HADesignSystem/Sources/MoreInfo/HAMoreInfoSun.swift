#if !os(watchOS)
import SwiftUI

/// What the sun's details add under its row: when it rises and sets next, and where it is in the
/// sky. The SwiftUI counterpart of the frontend's `more-info-sun`.
public struct HAMoreInfoSun: View {
    private let rows: [HAMoreInfoSunRow]
    private let now: Date

    public init(rows: [HAMoreInfoSunRow], now: Date) {
        self.rows = rows
        self.now = now
    }

    public var body: some View {
        VStack(spacing: .zero) {
            // `hr { margin: var(--ha-space-4) 0 }`
            Rectangle()
                .fill(Color.haDivider)
                .frame(height: DesignSystem.Border.Width.default)
                .padding(.vertical, DesignSystem.Spaces.two)
            ForEach(rows) { row in
                HStack(spacing: DesignSystem.Spaces.half) {
                    Text(row.label)
                    if let date = row.date {
                        HARelativeTime(date: date, now: now)
                    }
                    Spacer(minLength: DesignSystem.Spaces.one)
                    Text(row.value)
                }
                .lineLimit(1)
                .accessibilityElement(children: .combine)
            }
        }
        .font(.system(size: 14))
        .foregroundStyle(Color(uiColor: .label))
    }
}

#Preview {
    HAMoreInfoSun(
        rows: [
            HAMoreInfoSunRow(id: "rising", label: "Rising", date: Date(timeIntervalSinceNow: 43200), value: "8:46 AM"),
            HAMoreInfoSunRow(
                id: "setting",
                label: "Setting",
                date: Date(timeIntervalSinceNow: 72000),
                value: "4:27 PM"
            ),
            HAMoreInfoSunRow(id: "elevation", label: "Elevation", value: "-34.24°"),
            HAMoreInfoSunRow(id: "azimuth", label: "Azimuth", value: "275.57°"),
        ],
        now: Date()
    )
    .padding()
}

extension HAMoreInfoSun: FrontendComponent {
    public static var frontendComponentName: String { "more-info-sun" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
