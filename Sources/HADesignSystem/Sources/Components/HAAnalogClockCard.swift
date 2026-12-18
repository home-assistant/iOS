#if !os(watchOS)
import SwiftUI

/// A clock with hands on a card, under its title: the frontend's `hui-clock-card` with
/// `clock_style: analog`. ``HAClockCard`` is the same card in digits.
///
/// The instant is a parameter, as it is for ``HAClockCard``: the caller owns the ticking. The
/// face draws its hands for the time zone of its environment.
public struct HAAnalogClockCard: View {
    private let date: Date
    private let title: String?
    private let diameter: CGFloat
    private let showsSeconds: Bool
    private let showsBackground: Bool

    public init(
        date: Date,
        title: String? = nil,
        diameter: CGFloat = 160,
        showsSeconds: Bool = false,
        showsBackground: Bool = true
    ) {
        self.date = date
        self.title = title
        self.diameter = diameter
        self.showsSeconds = showsSeconds
        self.showsBackground = showsBackground
    }

    public var body: some View {
        if showsBackground {
            HACard { clock }
        } else {
            clock
        }
    }

    private var clock: some View {
        VStack(spacing: DesignSystem.Spaces.one) {
            if let title {
                Text(title)
                    .font(DesignSystem.Font.body)
                    // `--primary-text-color`, as the web writes it.
                    .foregroundStyle(.primary)
            }
            HAAnalogClock(date: date, diameter: diameter, showsSeconds: showsSeconds)
        }
        .frame(maxWidth: .infinity)
        .padding(DesignSystem.Spaces.two)
    }
}

#Preview {
    VStack {
        HAAnalogClockCard(date: Date(timeIntervalSince1970: 1_787_996_467), title: "Tokyo")
        HAAnalogClockCard(date: Date(timeIntervalSince1970: 1_787_996_467), diameter: 120, showsBackground: false)
    }
    .padding()
}

extension HAAnalogClockCard: FrontendComponent {
    public static var frontendComponentName: String {
        "hui-clock-card"
    }

    public static var frontendComponentVersion: String {
        "2026-12-18"
    }
}
#endif
