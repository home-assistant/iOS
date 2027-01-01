import Foundation

extension HABackdropFilter {
    /// The runtime's reading of a `backdrop-filter`, as the design system draws it.
    init(_ filter: ThemeBackdropFilter) {
        self.init(filter.steps.map { step in
            switch step {
            case let .blur(radius): .blur(radius)
            case let .brightness(amount): .brightness(amount)
            case let .contrast(amount): .contrast(amount)
            case let .saturate(amount): .saturate(amount)
            }
        })
    }
}
