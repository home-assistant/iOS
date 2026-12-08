import PromiseKit
@testable import Shared

/// Counts the post-import cleanups it is asked for and finishes each one straight away, so an import
/// never runs the real cleanup against the app's servers.
final class CountingLegacyModelManager: LegacyModelManager {
    private(set) var cleanupCallCount = 0

    override func cleanup(definitions: [CleanupDefinition] = CleanupDefinition.defaults) -> Promise<Void> {
        cleanupCallCount += 1
        return .value(())
    }
}
