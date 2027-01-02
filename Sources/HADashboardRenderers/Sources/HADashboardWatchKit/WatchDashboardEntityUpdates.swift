#if os(watchOS)
import SwiftUI

/// Has the host keep the states of the entities on screen fresh.
///
/// A watch gets no states pushed to it, and asking for all of a home's is slow. So the views say which
/// entities they are about while they are on screen, for the host to ask for those alone. It writes what
/// it hears with ``DashboardStateStore/update(_:)-(HAEntity)``, and says that it hasn't heard in a while
/// with ``DashboardStateStore/setStale(_:entityId:)``.
///
/// Two views can be about the same entity: it is on screen until each that started it has stopped it.
public struct WatchDashboardEntityUpdates {
    /// A view about these entities came on screen.
    public var start: ([String]) -> Void
    /// It went off it.
    public var stop: ([String]) -> Void

    public init(
        start: @escaping ([String]) -> Void = { _ in },
        stop: @escaping ([String]) -> Void = { _ in }
    ) {
        self.start = start
        self.stop = stop
    }
}

public extension EnvironmentValues {
    @Entry var watchDashboardEntityUpdates = WatchDashboardEntityUpdates()
}
#endif
