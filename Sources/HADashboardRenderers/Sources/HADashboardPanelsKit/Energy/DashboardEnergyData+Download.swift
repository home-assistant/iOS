import Foundation
import HADashboardUIKit

extension DashboardEnergyData {
    /// `downloadEnergyData`: a row per statistic with its change at each time, as `energy.csv` in
    /// the temporary folder. `nil` when it could not be written.
    func downloadFile() -> URL? {
        let starts = changes.starts
        let formatter = ISO8601DateFormatter()
        var lines = ["entity_id,type,unit," + starts.map { formatter.string(from: $0) }.joined(separator: ",")]
        for (statistic, changes) in changes.byStatistic.sorted(by: { $0.key < $1.key }) {
            let byStart = Dictionary(changes.map { ($0.start, $0.value) }, uniquingKeysWith: { first, _ in first })
            let unit = metadata[statistic]?.unit ?? ""
            lines.append(
                "\(statistic),,\(unit)," + starts.map { byStart[$0].map { String($0) } ?? "" }.joined(separator: ",")
            )
        }
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("energy.csv")
        guard (try? lines.joined(separator: "\n").write(to: url, atomically: true, encoding: .utf8)) != nil else {
            return nil
        }
        return url
    }
}
