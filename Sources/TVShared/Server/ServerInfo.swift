import Foundation

/// What the TV keeps of a server it is signed in to. Its tokens are kept apart, in the keychain.
public struct ServerInfo: Codable, Equatable, Sendable {
    public var name: String
    /// The addresses the server is reached at, in the order to try them.
    public var urls: [URL]
    /// The client the TV's tokens were issued to.
    public var clientID: String

    public init(name: String, urls: [URL], clientID: String) {
        self.name = name
        self.urls = urls
        self.clientID = clientID
    }
}
