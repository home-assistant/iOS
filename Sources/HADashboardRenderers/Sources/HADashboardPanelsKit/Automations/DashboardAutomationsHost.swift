import HADashboardUIKit
import SwiftUI

/// What the automation, script and scene editors, the traces and the blueprints need from the app
/// that shows them, besides what every page does: the server's answers to their requests, and
/// what they follow on it.
@MainActor
public protocol DashboardAutomationsHost: DashboardPanelsHost {
    /// The frontend's own automation editor in a web view, for a host that has one.
    associatedtype WebAutomationEditor: View = EmptyView

    /// Reads what the editors, traces and blueprints show, or asks the server to do what they
    /// offer: over REST for a request with a ``AutomationsServerRequest/path``, over the WebSocket
    /// with its ``AutomationsServerRequest/command`` otherwise. The server's answer (`null` for a
    /// request that answers nothing), or what it said went wrong.
    func automations(_ request: AutomationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    /// What the server says of a subscription from now on, a message at a time. The stream ends
    /// when the server stops, and the subscription when the stream is let go of.
    func automationsUpdates(_ subscription: AutomationsServerSubscription) -> AsyncStream<HADashboardValue>
    /// Whether the user can go on in the frontend's own automation editor
    /// (``webAutomationEditor(address:onMove:onUseNativeEditor:)``).
    var offersWebAutomationEditor: Bool { get }
    /// The frontend's own automation editor, drawn in the place of the native one with no bar over
    /// it. The host lets the page run edge to edge: the frontend keeps clear of the safe areas
    /// itself.
    /// - Parameters:
    ///   - address: the page it opens on.
    ///   - onMove: called with the path of every page the frontend goes to.
    ///   - onUseNativeEditor: called when the user goes back to the native editor. The host has
    ///     asked about changes that are not saved by then: only the web view knows of them.
    @ViewBuilder
    func webAutomationEditor(
        address: String,
        onMove: @escaping (String) -> Void,
        onUseNativeEditor: @escaping () -> Void
    ) -> WebAutomationEditor
}

public extension DashboardAutomationsHost {
    /// A host without a web view has the native editor only.
    var offersWebAutomationEditor: Bool {
        false
    }

    /// A host that follows nothing has nothing to say.
    func automationsUpdates(_ subscription: AutomationsServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { $0.finish() }
    }
}

public extension DashboardAutomationsHost where WebAutomationEditor == EmptyView {
    func webAutomationEditor(
        address: String,
        onMove: @escaping (String) -> Void,
        onUseNativeEditor: @escaping () -> Void
    ) -> EmptyView {
        EmptyView()
    }
}

extension DashboardAutomationsHost {
    /// Reads one of the server's answers and what it holds: `nil` when the server could not be
    /// asked.
    func automations<Value>(
        _ request: AutomationsServerRequest,
        _ read: (HADashboardValue) -> Value?
    ) async -> Value? {
        switch await automations(request) {
        case let .success(value): read(value)
        case .failure: nil
        }
    }
}
