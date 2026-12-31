#if os(macOS)
import PromiseKit

public extension HomeAssistantAPI {
    /// A Mac has no watch, so there are no complications to update.
    func updateComplications(passively: Bool) -> Promise<Void> {
        .value(())
    }
}
#endif
