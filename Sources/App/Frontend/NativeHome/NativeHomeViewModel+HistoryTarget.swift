import Foundation
import HADashboardUIKit

extension NativeHomeViewModel {
    /// The sources the history page was last showing for this server, for it to open on again when
    /// its address names none, as the frontend keeps them (`historyPickedValue` in its local
    /// storage).
    var lastHistoryTarget: HistoryTarget? {
        get {
            UserDefaults.standard.data(forKey: historyTargetKey)
                .flatMap { try? JSONDecoder().decode(HistoryTarget.self, from: $0) }
        }
        set {
            if let newValue, !newValue.isEmpty, let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: historyTargetKey)
            } else {
                UserDefaults.standard.removeObject(forKey: historyTargetKey)
            }
        }
    }

    private var historyTargetKey: String {
        "nativeHome.historyTarget.\(server.identifier.rawValue)"
    }
}
