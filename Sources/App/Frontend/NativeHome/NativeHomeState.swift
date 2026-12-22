import Combine
import Foundation
import Shared

/// Whether the App Labs native home is switched on.
///
/// Mirrors ``NativeTabBarState``: one object watching the labs store, so every scene sees the same
/// answer and sees it change without being rebuilt.
final class NativeHomeState: ObservableObject {
    static let shared = NativeHomeState()

    @Published private(set) var isEnabled: Bool

    private var cancellables = Set<AnyCancellable>()

    /// A state that follows nothing and stays as it is given, for previews and tests.
    init(isEnabled: Bool) {
        self.isEnabled = isEnabled
    }

    init() {
        self.isEnabled = AppLabsFeature.nativeHome.isEnabled

        Current.appLabs.enabledFeatureIdsPublisher
            .map { AppLabsFeature.nativeHome.isEnabled(in: $0) }
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isEnabled in
                self?.isEnabled = isEnabled
            }
            .store(in: &cancellables)
    }
}
