import Foundation

/// Where a system page is with what it reads from the server.
public enum DashboardSystemLoadState<Value> {
    case loading
    case loaded(Value)
    case failed(String?)

    public var value: Value? {
        if case let .loaded(value) = self {
            return value
        }
        return nil
    }
}
