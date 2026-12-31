import Foundation
import Shared

/// Keeps the entities a dashboard has on screen up to date the way the rest of the watch does, with a
/// `WatchEntityStatePoller` for each.
@MainActor
final class WatchHomeDashboardEntityPollers {
    private struct Followed {
        let poller: WatchEntityStatePoller
        /// How many views on screen are about the entity.
        var views = 1
    }

    private let serverId: String
    private let states: DashboardStateStore
    private var followed: [String: Followed] = [:]
    /// Told each time the server answered about one of them.
    var onAnswer: (() -> Void)?

    init(serverId: String, states: DashboardStateStore) {
        self.serverId = serverId
        self.states = states
    }

    func start(_ entityIds: [String]) {
        for entityId in entityIds {
            guard followed[entityId] == nil else {
                followed[entityId]?.views += 1
                continue
            }
            let poller = WatchEntityStatePoller(entityId: entityId, serverId: serverId)
            followed[entityId] = Followed(poller: poller)
            poller.start { [weak self, states] snapshot in
                if let entity = snapshot.entity {
                    states.update(entity)
                    self?.onAnswer?()
                }
                states.setStale(snapshot.isStale, entityId: entityId)
            }
        }
    }

    func stop(_ entityIds: [String]) {
        for entityId in entityIds {
            guard let views = followed[entityId]?.views else { continue }
            guard views == 1 else {
                followed[entityId]?.views = views - 1
                continue
            }
            followed[entityId]?.poller.stop()
            followed[entityId] = nil
        }
    }

    /// Asks for all of them shortly, to show what an action did: it can be about more than the entity that
    /// was tapped.
    func refresh(after delay: TimeInterval) {
        for entity in followed.values {
            entity.poller.refresh(after: delay)
        }
    }
}
