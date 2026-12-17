import Combine
import Foundation
import HAKit

/// The live states a dashboard draws from.
///
/// It is read two ways. A card about one entity observes that entity through
/// ``observable(for:)``. A card that counts across many ("3 lights on") observes the store itself,
/// whose ``revision`` moves at most once a second however often states change.
@MainActor
public final class DashboardStateStore: ObservableObject {
    /// Counts up while states are changing, throttled, for the views that read many entities.
    @Published public private(set) var revision = 0

    /// What a change of states is made inside of, for a renderer that moves its views to what
    /// they now show instead of jumping to it. `isFirstStates` says the states are the first the
    /// dashboard has, which are drawn as they are. It has to run `change`, once.
    public var transaction: (_ isFirstStates: Bool, _ change: () -> Void) -> Void = { _, change in change() }

    private var states: HACachedStates
    private var observables: [String: DashboardEntityObservable] = [:]
    private var revisionTask: Task<Void, Never>?
    private var hasPendingRevision = false

    private static let revisionInterval: Duration = .seconds(1)

    public init(entities: [HAEntity] = []) {
        self.states = HACachedStates(
            entitiesDictionary: Dictionary(entities.map { ($0.entityId, $0) }, uniquingKeysWith: { first, _ in first })
        )
    }

    public var all: Set<HAEntity> {
        states.all
    }

    /// The states as they are now, as a value: for code that reads them outside the main actor's
    /// reach, such as a condition's closures.
    public var snapshot: HACachedStates {
        states
    }

    public func entity(_ entityId: String) -> HAEntity? {
        states[entityId]
    }

    public func state(_ entityId: String) -> String? {
        states[entityId]?.state
    }

    /// The observable for an entity. The same object every time, so a view that is rebuilt keeps
    /// observing the one it already had.
    public func observable(for entityId: String) -> DashboardEntityObservable {
        if let observable = observables[entityId] {
            return observable
        }
        let observable = DashboardEntityObservable(entityId: entityId, entity: states[entityId])
        observables[entityId] = observable
        return observable
    }

    /// Takes the server's latest states and tells whoever is watching an entity that changed.
    ///
    /// The change is made inside ``transaction``, so that every view drawn from a state can move
    /// to what it now shows.
    public func update(_ newStates: HACachedStates) {
        transaction(states.all.isEmpty) {
            states = newStates
            for (entityId, observable) in observables {
                let entity = newStates[entityId]
                if observable.entity != entity {
                    observable.entity = entity
                }
            }
            scheduleRevision()
        }
    }

    /// Moves `revision` right away for a first change, then no more than once per interval while
    /// changes keep coming.
    private func scheduleRevision() {
        guard revisionTask == nil else {
            hasPendingRevision = true
            return
        }
        // Inside the transaction of the update that asked for it, or one of its own when it
        // comes later.
        transaction(false) {
            revision += 1
        }
        revisionTask = Task { [weak self] in
            try? await Task.sleep(for: Self.revisionInterval)
            guard let self else {
                return
            }
            revisionTask = nil
            if hasPendingRevision {
                hasPendingRevision = false
                scheduleRevision()
            }
        }
    }
}
