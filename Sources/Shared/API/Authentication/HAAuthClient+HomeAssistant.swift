import Foundation
import HAAuthKit

public extension HAAuthClient {
    /// How this app introduces itself to a server. Debug builds are a client of their own, with their
    /// own callback scheme, so a development build and the App Store one can be installed side by side.
    static func homeAssistant(isDebug: Bool) -> HAAuthClient {
        if isDebug {
            return HAAuthClient(
                clientID: "https://home-assistant.io/iOS/dev-auth",
                redirectURI: "homeassistant-dev://auth-callback"
            )
        } else {
            return HAAuthClient(
                clientID: "https://home-assistant.io/iOS",
                redirectURI: "homeassistant://auth-callback"
            )
        }
    }
}
