import Foundation
import HAKit

/// The subscriptions a dashboard's owner holds on a server, cancelled together when it goes away.
final class DashboardSubscriptions {
    private var tokens: [HACancellable] = []

    func add(_ token: HACancellable?) {
        if let token {
            tokens.append(token)
        }
    }

    func cancelAll() {
        tokens.forEach { $0.cancel() }
        tokens = []
    }

    deinit {
        tokens.forEach { $0.cancel() }
    }
}
