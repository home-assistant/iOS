import Foundation
import Shared

/// Remembers which custom widget tile's action just finished, so the widget redrawn right after can
/// sweep a ring closed around its icon — the way a Shortcuts widget confirms a shortcut ran.
///
/// WidgetKit only redraws a widget once the intent a tap ran has returned, and suspends the widget
/// extension soon after, so a ring can't follow an action while it runs. It confirms one instead:
/// the intent records the tile once its action succeeds, and the timeline the widget is redrawn
/// with — built moments later, in the same process — draws the ring from that redraw on, then takes
/// it off with a later entry. Kept in memory only, and only briefly: there is nothing to clear.
enum CustomWidgetItemCompletion {
    struct Completion: Equatable {
        let widgetId: String
        let itemId: String
        let date: Date
    }

    /// How long the ring takes to close.
    static let sweepDuration = WidgetTileActionCompletionRing.sweepDuration
    /// How long the closed ring stays before it goes.
    static let holdDuration: TimeInterval = 0.8
    /// How long a tile shows the ring, from the redraw that starts it.
    static var ringDuration: TimeInterval { sweepDuration + holdDuration }

    private static let lock = NSLock()
    private static var completions: [String: Completion] = [:]

    static func record(widgetId: String?, itemId: String?) {
        guard let widgetId, let itemId else { return }
        let completion = Completion(widgetId: widgetId, itemId: itemId, date: Current.date())
        lock.lock()
        completions[widgetId] = completion
        lock.unlock()
    }

    /// The tile of `widgetId` whose action finished recently enough at `date` to still be confirmed:
    /// the redraw that follows an intent comes well within ``ringDuration``, a later one shouldn't
    /// ring a tile the person has long moved on from.
    static func recent(widgetId: String, at date: Date) -> Completion? {
        lock.lock()
        defer { lock.unlock() }
        guard let completion = completions[widgetId],
              date < completion.date.addingTimeInterval(ringDuration) else { return nil }
        return completion
    }
}
