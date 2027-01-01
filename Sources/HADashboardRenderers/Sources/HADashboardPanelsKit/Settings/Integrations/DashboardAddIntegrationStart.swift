import Foundation

/// What "Add integration" opens on (`AddIntegrationDialogParams`).
public enum DashboardAddIntegrationStart: Hashable, Sendable {
    /// Everything that can be added.
    case all
    /// One integration: its discovered devices when it has some, else its set-up.
    case domain(String)
    /// A device of one integration: it joins the network of a protocol that is set up, and is set up
    /// with any other integration as ``domain(_:)`` is.
    case device(domain: String)
    /// A brand's integrations.
    case brand(String)
}
