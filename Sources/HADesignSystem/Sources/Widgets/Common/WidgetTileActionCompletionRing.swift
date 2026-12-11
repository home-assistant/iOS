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

    /// The width WidgetKit draws a circular progress view's ring at, so the closed ring matches it.
    static let lineWidth: CGFloat = 4

    public var body: some View {
        Group {
            if Date() >= startDate.addingTimeInterval(Self.sweepDuration) {
                // Nothing left to sweep: the ring is closed, and a plain circle draws it the same in
                // a widget and anywhere else, where a circular progress view is a spinner instead.
                Circle().strokeBorder(color, lineWidth: Self.lineWidth)
            } else {
                ProgressView(
                    timerInterval: startDate ... startDate.addingTimeInterval(Self.sweepDuration),
                    countsDown: false,
                    label: { EmptyView() },
                    currentValueLabel: { EmptyView() }
                )
                .progressViewStyle(.circular)
                .tint(color)
            }
        }
        .accessibilityHidden(true)
    }
}

#Preview {
    HStack(spacing: 24) {
        // Closed, the way it holds once the sweep is done.
        WidgetTileActionCompletionRing(startDate: .distantPast, color: .yellow)
        // Sweeping, from when the preview appeared.
        WidgetTileActionCompletionRing(startDate: .now, color: .blue)
    }
    .frame(height: 50)
    .padding()
}
#endif
