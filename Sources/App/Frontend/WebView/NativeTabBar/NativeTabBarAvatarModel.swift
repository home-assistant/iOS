import Combine
import HAKit
import Shared
import UIKit

/// The user's profile picture for the bars that show it, kept as it is on the server.
///
/// It listens to who the user is and to the picture their person has, rather than to the bar being
/// drawn again: after a relaunch in which nothing of the sidebar changed, the user arrives without
/// the bar being drawn, and the picture would never be asked for.
@available(iOS 26, *)
@MainActor
final class NativeTabBarAvatarModel: ObservableObject {
    /// Nil until there is one, and once the user has none.
    @Published private(set) var picture: UIImage?

    private static let personDomain = "person"
    private static let userIdAttribute = "user_id"
    private static let pictureAttribute = "entity_picture"

    private weak var sidebar: MacSidebarViewModel?
    private var isActive = false
    /// The address of the picture the user's person has, once the states said so: what it holds is
    /// nil for a person with no picture.
    private var picturePath: String??
    /// Whether the last download failed: what is shown then is the picture kept from before.
    private var couldNotFetch = false
    private var userObserver: AnyCancellable?
    private var statesToken: HACancellable?
    private var pictureToken: HACancellable?

    deinit {
        statesToken?.cancel()
        pictureToken?.cancel()
    }

    /// Follows the picture of a sidebar's user, or stops while no bar shows it.
    func follow(_ sidebar: MacSidebarViewModel, isActive: Bool) {
        guard self.sidebar !== sidebar || self.isActive != isActive else { return }
        if self.sidebar !== sidebar {
            picture = nil
        }
        self.sidebar = sidebar
        self.isActive = isActive
        stop()
        guard isActive else { return }
        showCachedPicture()
        userObserver = sidebar.$user
            .removeDuplicates { $0?.id == $1?.id }
            .sink { [weak self] user in
                guard let user else { return }
                self?.userDidArrive(user)
            }
    }

    /// Asks once more for a picture the user has and that could not be downloaded.
    func retryIfMissing() {
        guard isActive, picture == nil || couldNotFetch, picturePath != .some(nil),
              let user = sidebar?.user else { return }
        load(for: user)
    }

    private func stop() {
        userObserver = nil
        statesToken?.cancel()
        statesToken = nil
        pictureToken?.cancel()
        pictureToken = nil
        picturePath = nil
    }

    private func userDidArrive(_ user: HAResponseCurrentUser) {
        load(for: user)
        statesToken?.cancel()
        picturePath = nil
        statesToken = api?.connection.caches.states(statesFilter).subscribe { [weak self] _, states in
            Task { @MainActor [weak self] in
                self?.statesDidChange(states, user: user)
            }
        }
    }

    private func statesDidChange(_ states: HACachedStates, user: HAResponseCurrentUser) {
        guard statesToken != nil, let person = states.all.first(where: {
            $0.domain == Self.personDomain && $0.attributes[Self.userIdAttribute] as? String == user.id
        }) else { return }
        let path = person.attributes[Self.pictureAttribute] as? String
        let known = picturePath
        guard known != .some(path) else { return }
        picturePath = .some(path)
        // The first news is of the picture being loaded already.
        if known != nil {
            load(for: user)
        }
    }

    private func load(for user: HAResponseCurrentUser) {
        pictureToken?.cancel()
        couldNotFetch = false
        pictureToken = api?.profilePicture(for: user, onFetchFailure: { [weak self] in
            self?.couldNotFetch = true
        }, completion: { [weak self] picture in
            self?.picture = picture
        })
    }

    private func showCachedPicture() {
        api?.cachedProfilePicture { [weak self] cached in
            guard let self, picture == nil else { return }
            picture = cached
        }
    }

    private var api: HomeAssistantAPI? {
        sidebar.flatMap { Current.api(for: $0.server) }
    }

    private var statesFilter: [String: Any] {
        guard let sidebar, sidebar.server.info.version > .canSubscribeEntitiesChangesWithFilter else { return [:] }
        return ["include": ["domains": [Self.personDomain]]]
    }
}
