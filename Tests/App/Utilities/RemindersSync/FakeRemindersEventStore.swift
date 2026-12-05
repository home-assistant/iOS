import EventKit
import Foundation

/// An event store that serves fixed Reminders lists and reminders, answers the access request with
/// a fixed result, and records writes instead of sending them to the Reminders database, so a sync
/// can run end to end whatever access the test host has.
///
/// Configure it before handing it to the code under test; the recorded writes are read back after.
final class FakeRemindersEventStore: EKEventStore, @unchecked Sendable {
    struct AccessFailure: Error {}

    private let lock = NSLock()
    private var storedCalendars: [EKCalendar] = []
    private var storedReminders: [EKReminder] = []
    private var savedTitles: [String] = []
    private var removedTitles: [String] = []
    private var commitCount = 0
    private var accessRequestCount = 0

    /// The answer to the full-access request: granted, refused, or failed with an error.
    var accessAnswer: Bool? = false

    var lists: [EKCalendar] {
        get { lock.withLock { storedCalendars } }
        set { lock.withLock { storedCalendars = newValue } }
    }

    var reminders: [EKReminder] {
        get { lock.withLock { storedReminders } }
        set { lock.withLock { storedReminders = newValue } }
    }

    var saved: [String] { lock.withLock { savedTitles } }
    var removed: [String] { lock.withLock { removedTitles } }
    var commits: Int { lock.withLock { commitCount } }
    var accessRequests: Int { lock.withLock { accessRequestCount } }

    /// Adds a Reminders list of this store's own.
    @discardableResult
    func addList(_ title: String) -> EKCalendar {
        let calendar = EKCalendar(for: .reminder, eventStore: self)
        calendar.title = title
        lists.append(calendar)
        return calendar
    }

    /// Adds a reminder of this store's own, returned by every fetch.
    @discardableResult
    func addReminder(_ title: String, completed: Bool = false) -> EKReminder {
        let reminder = EKReminder(eventStore: self)
        reminder.title = title
        reminder.isCompleted = completed
        reminders.append(reminder)
        return reminder
    }

    override func calendars(for entityType: EKEntityType) -> [EKCalendar] {
        lists
    }

    override func calendar(withIdentifier identifier: String) -> EKCalendar? {
        lists.first { $0.calendarIdentifier == identifier }
    }

    override func predicateForReminders(in calendars: [EKCalendar]?) -> NSPredicate {
        NSPredicate(value: true)
    }

    override func fetchReminders(
        matching predicate: NSPredicate,
        completion: @escaping ([EKReminder]?) -> Void
    ) -> Any {
        completion(reminders)
        return NSObject()
    }

    override func save(_ reminder: EKReminder, commit: Bool) throws {
        lock.withLock { savedTitles.append(reminder.title) }
    }

    override func remove(_ reminder: EKReminder, commit: Bool) throws {
        lock.withLock { removedTitles.append(reminder.title) }
    }

    override func commit() throws {
        lock.withLock { commitCount += 1 }
    }

    override func requestFullAccessToReminders(completion: @escaping EKEventStoreRequestAccessCompletionHandler) {
        lock.withLock { accessRequestCount += 1 }
        if let accessAnswer {
            completion(accessAnswer, nil)
        } else {
            completion(false, AccessFailure())
        }
    }
}
