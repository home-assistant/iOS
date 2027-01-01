#if os(watchOS)
import SwiftUI

/// One of the things a ``WatchHoldPrompt`` offers to do.
public struct WatchHoldPromptAction {
    public var label: String
    public var role: ButtonRole?
    public var perform: @MainActor () -> Void

    public init(label: String, role: ButtonRole? = nil, perform: @escaping @MainActor () -> Void) {
        self.label = label
        self.role = role
        self.perform = perform
    }
}
#endif
