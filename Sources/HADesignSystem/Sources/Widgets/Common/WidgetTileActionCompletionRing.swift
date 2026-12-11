#if !os(watchOS)
import SwiftUI

/// The ring that sweeps closed around a tile's icon once its action has run, the way a Shortcuts
/// widget confirms a shortcut ran.
///
/// A widget can't run animations of its own, but WidgetKit keeps a timer-driven progress view moving,
/// so the ring closes over ``sweepDuration`` from the redraw that starts it and stays closed until the
/// widget moves on to an entry without it.
public struct WidgetTileActionCompletionRing: View {
    public static let sweepDuration: TimeInterval = 1.0

    let startDate: Date
    let color: Color

    public init(startDate: Date, color: Color) {
        self.startDate = startDate
        self.color = color
    }

    public var body: some View {
        ProgressView(
            timerInterval: startDate ... startDate.addingTimeInterval(Self.sweepDuration),
            countsDown: false,
            label: { EmptyView() },
            currentValueLabel: { EmptyView() }
        )
        .progressViewStyle(.circular)
        .tint(color)
        .accessibilityHidden(true)
    }
}
#endif
