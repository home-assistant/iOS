#if !os(watchOS)
import Foundation

/// One option of an ``HASelect``: what choosing it sets, and what it is called.
public struct HASelectOption<ID: Hashable>: Identifiable {
    public let id: ID
    public let title: String

    public init(id: ID, title: String) {
        self.id = id
        self.title = title
    }
}
#endif
