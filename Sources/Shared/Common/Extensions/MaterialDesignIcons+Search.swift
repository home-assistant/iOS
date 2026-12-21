import Foundation
import HAIconicKit

public extension [MaterialDesignIcons] {
    func filtered(bySearchTerm searchTerm: String) -> [MaterialDesignIcons] {
        let key = MaterialDesignIcons.searchKey(for: searchTerm)
        guard key.count >= 2 else { return self }
        return filter { $0.name.contains(key) }
    }
}

private extension MaterialDesignIcons {
    static func searchKey(for searchTerm: String) -> String {
        var key = searchTerm.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if key.hasPrefix("mdi:") {
            key.removeFirst(4)
        }
        return key
            .replacingOccurrences(of: "-", with: "_")
            .replacingOccurrences(of: " ", with: "_")
    }
}
