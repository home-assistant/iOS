import Foundation

/// Fewer readings for a line chart than a busy sensor sends: a phone's chart has a few hundred
/// points across, and drawing tens of thousands of readings makes scrolling past it stutter.
///
/// The readings are split into buckets in order; each bucket keeps its lowest and its highest
/// reading, in the order they came, so that a spike stays on the chart. The first and the last
/// reading are always kept, so the line still starts and ends where it did.
public enum HistoryThinning {
    /// The buckets a line is thinned to: twice as many readings at most.
    public static let defaultBuckets = 400

    public static func thin<Item>(
        _ items: [Item],
        buckets: Int = defaultBuckets,
        value: (Item) -> Double
    ) -> [Item] {
        guard buckets > 0, items.count > buckets * 2 else {
            return items
        }
        var kept: [Item] = [items[0]]
        let inner = items.count - 2
        for bucket in 0 ..< buckets {
            let start = 1 + inner * bucket / buckets
            let end = 1 + inner * (bucket + 1) / buckets
            guard start < end else {
                continue
            }
            var low = start, high = start
            for index in start ..< end {
                if value(items[index]) < value(items[low]) {
                    low = index
                }
                if value(items[index]) > value(items[high]) {
                    high = index
                }
            }
            kept.append(items[min(low, high)])
            if low != high {
                kept.append(items[max(low, high)])
            }
        }
        kept.append(items[items.count - 1])
        return kept
    }
}
