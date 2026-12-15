import Foundation

/// A dashboard: the frontend's `LovelaceConfig`.
public struct LovelaceDashboard: Equatable, Sendable {
    public let title: String?
    public let views: [LovelaceView]
    /// Set when the dashboard is generated rather than written: its views come from a strategy.
    public let strategy: LovelaceStrategyReference?

    public init(title: String? = nil, views: [LovelaceView], strategy: LovelaceStrategyReference? = nil) {
        self.title = title
        self.views = views
        self.strategy = strategy
    }

    init(value: LovelaceValue) {
        self.title = value["title"]?.stringValue
        self.views = (value["views"]?.arrayValue ?? []).enumerated().map { index, view in
            LovelaceView(value: view, index: index)
        }
        self.strategy = LovelaceStrategyReference(value: value["strategy"])
    }

    /// The view at `path`, which is a view's `path` or, for a view without one, its index.
    public func view(atPath path: String) -> LovelaceView? {
        views.first { $0.path == path } ?? Int(path).flatMap { views.indices.contains($0) ? views[$0] : nil }
    }
}
