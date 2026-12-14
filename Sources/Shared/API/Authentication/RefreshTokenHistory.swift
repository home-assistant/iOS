import Foundation
import HAAuthKit

/// Detects a server address that two different Home Assistant systems answer. Defined by HAAuthKit;
/// the app keeps its own name for it.
public typealias RefreshTokenHistory = HARefreshTokenHistory

public extension RefreshTokenHistory {
    /// The app's history: kept in its settings store and measured with its clock, both looked up on
    /// each use.
    init() {
        self.init(
            defaultsProvider: { HANetworkingEnvironment.current.prefs },
            now: { HANetworkingEnvironment.current.date() }
        )
    }
}
