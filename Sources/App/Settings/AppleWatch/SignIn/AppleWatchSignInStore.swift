import Combine
import Foundation
import HADevicePairing
import Shared

/// What the paired watch last said of how it is signed in to each server, and when to ask for more.
@MainActor
final class AppleWatchSignInStore: ObservableObject {
    /// Replaceable so tests keep a state of their own.
    static var shared = AppleWatchSignInStore()

    private static let statesKey = "appleWatchSignInStates"

    /// Empty for a watch app that shares the phone's session for every server and knows of nothing else.
    @Published private(set) var states: [String: WatchSignInState]
    /// A code scanned before the app had a server. It is gone back to once there is one.
    var pendingOffer: WatchPairingOffer?

    private let defaults: UserDefaults
    private let reminder: SignInReminder
    private let isWatchAppInstalled: () -> Bool

    init(
        defaults: UserDefaults = .standard,
        isWatchAppInstalled: @escaping () -> Bool = {
            if case .paired(.installed) = Communicator.shared.lastKnownWatchState { true } else { false }
        }
    ) {
        self.defaults = defaults
        self.reminder = SignInReminder(interval: .week, defaults: defaults)
        self.isWatchAppInstalled = isWatchAppInstalled
        self.states = Self.states(from: defaults.dictionary(forKey: Self.statesKey))
    }

    func state(of server: Server) -> WatchSignInState {
        states[server.identifier.rawValue] ?? .signedOut
    }

    /// The servers the watch is to get a sign-in of its own for, in place of the phone's or of one that ended.
    func pending(among servers: [Server] = Current.servers.all) -> [Server] {
        guard isWatchAppInstalled() else { return [] }
        let pending = servers.filter { [.iPhone, .ended].contains(state(of: $0)) }
        guard !pending.isEmpty else { return [] }
        // Nobody has to be reminded of a server that the watch doesn't show.
        let hiddenServerIds = WatchServerSettings.hiddenServerIds()
        return pending.filter { !hiddenServerIds.contains($0.identifier.rawValue) }
    }

    // MARK: - What the watch says

    func update(from context: [String: Any]) {
        set(Self.states(from: context[WatchContext.signIn.rawValue] as? [String: Any]))
    }

    /// The watch answered that it is signed in, ahead of its next context.
    func markSignedIn(to server: Server) {
        var states = states
        states[server.identifier.rawValue] = .own
        set(states)
    }

    private func set(_ states: [String: WatchSignInState]) {
        guard states != self.states else { return }
        self.states = states
        defaults.set(states.mapValues(\.rawValue), forKey: Self.statesKey)
    }

    private static func states(from content: [String: Any]?) -> [String: WatchSignInState] {
        (content ?? [:]).compactMapValues { ($0 as? String).map { WatchSignInState(rawValue: $0) ?? .unknown } }
    }

    // MARK: - Announcement

    /// Whether to tell someone who already used the watch app that it needs its own sign-in.
    func isAnnouncementDue(servers: [Server] = Current.servers.all) -> Bool {
        pending(among: servers).contains { state(of: $0) == .iPhone } && reminder.isDue()
    }

    func markAnnouncementShown() {
        reminder.markShown()
    }
}
