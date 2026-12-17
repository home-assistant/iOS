#if !os(watchOS)
import Foundation

/// One of the plain buttons under an entity's details: "Run actions", "Increment", "Reset".
public struct HAMoreInfoAction: Identifiable {
    public let id: String
    public let title: String
    public let isDisabled: Bool
    public let action: () -> Void

    public init(id: String, title: String, isDisabled: Bool = false, action: @escaping () -> Void) {
        self.id = id
        self.title = title
        self.isDisabled = isDisabled
        self.action = action
    }
}
#endif
