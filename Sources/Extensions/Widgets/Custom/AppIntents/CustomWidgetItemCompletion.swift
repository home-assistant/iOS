import Foundation
import Shared

/// Remembers which custom widget tile's action just finished, so the widget redrawn right after can
/// sweep a ring closed around its icon — the way a Shortcuts widget confirms a shortcut ran.
///
/// WidgetKit only redraws a widget once the intent a tap ran has returned, and suspends the widget
/// extension soon after, so a ring can't follow an action while it runs. It confirms one instead:
/// the intent records the tile once its action succeeds, and the timeline the widget is redrawn
/// with draws the ring from that redraw on, then takes it off with a later entry.
///
/// Kept in the app group's defaults: the intents are built into the app as well as the widget
/// extension, so the one that ran may not be the process that draws the widget.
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

    private static let itemIdKey = "itemId"
    private static let dateKey = "date"
    private static let lock = NSLock()

    static func record(widgetId: String?, itemId: String?) {
        guard let widgetId, let itemId else { return }
        let now = Current.date()
        lock.lock()
        defer { lock.unlock() }
        // Whatever no redraw will ever confirm again goes, so the record stays a handful of entries.
        var completions = stored().filter { now < Self.expiry(of: $0.value) }
        completions[widgetId] = [itemIdKey: itemId, dateKey: now.timeIntervalSince1970]
        Current.settingsStore.customWidgetItemCompletions = completions
    }

    /// The tile of `widgetId` whose action finished recently enough at `date` to still be confirmed:
    /// the redraw that follows an intent comes well within ``ringDuration``, a later one shouldn't
    /// ring a tile the person has long moved on from.
    static func recent(widgetId: String, at date: Date) -> Completion? {
        lock.lock()
        defer { lock.unlock() }
        guard let stored = stored()[widgetId],
              let itemId = stored[itemIdKey] as? String,
              let timestamp = stored[dateKey] as? TimeInterval,
              date < expiry(of: stored) else {
            return nil
        }
        return Completion(widgetId: widgetId, itemId: itemId, date: Date(timeIntervalSince1970: timestamp))
    }

    private static func stored() -> [String: [String: Any]] {
        Current.settingsStore.customWidgetItemCompletions
    }

    private static func expiry(of stored: [String: Any]) -> Date {
        let timestamp = stored[dateKey] as? TimeInterval ?? 0
        return Date(timeIntervalSince1970: timestamp).addingTimeInterval(ringDuration)
    }
}
