import Foundation

/// Raised when a server has no usable active URL for a request. Lives in HANetworking because
/// `ConnectionInfo` throws it; `AuthenticationAPI` in Shared does too.
public enum ServerConnectionError: Error {
    case noActiveURL(_ serverName: String)
}
