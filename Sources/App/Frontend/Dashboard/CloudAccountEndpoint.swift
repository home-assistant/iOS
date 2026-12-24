import Foundation
import Shared

/// The REST endpoints Home Assistant Cloud's account forms post an address, a password or a code
/// to, under `/api/`, as the frontend does.
///
/// They are no App Intent's (``VoiceEndpoint`` has the ones that are): an intent's parameters are the
/// system's to keep and to show. What is sent here is never written to a log either.
enum CloudAccountEndpoint: String, CaseIterable {
    /// `{email, password | code, check_connection?}`: signs the server in to Cloud.
    case login = "cloud/login"
    /// `{email, password}`: makes an account, which signs in on its own once its address is confirmed.
    case register = "cloud/register_auto_login"
    /// `{email}`: has a link to a new password sent.
    case forgotPassword = "cloud/forgot_password"

    /// The fields the forms send.
    enum Field: String, CaseIterable {
        case email
        case password
        /// The code of a second factor, in place of the password.
        case code
        /// Whether to say so when the account is already connected elsewhere, rather than take over.
        case checkConnection = "check_connection"
    }

    /// The path under `/api/`, component by component.
    var pathComponents: [String] {
        rawValue.split(separator: "/").map(String.init)
    }

    /// The endpoint a request of the forms is sent to, or `nil` when the path is none of them or the
    /// method is not `POST`.
    static func endpoint(method: String?, path: String?) -> CloudAccountEndpoint? {
        guard let method, let path, HomeAssistantRESTClient.Method(rawValue: method) == .post else {
            return nil
        }
        return CloudAccountEndpoint(rawValue: path)
    }

    /// Whether a body is what the endpoint is sent, and nothing more.
    func allows(body: [String: Any]) -> Bool {
        var fields: [Field: Any] = [:]
        for (name, value) in body {
            guard let field = Field(rawValue: name) else {
                return false
            }
            fields[field] = value
        }
        guard fields.removeValue(forKey: .email) is String else {
            return false
        }
        switch self {
        case .login:
            if let checksConnection = fields.removeValue(forKey: .checkConnection), !(checksConnection is Bool) {
                return false
            }
            let secret = fields[.password] ?? fields[.code]
            return fields.count == 1 && secret is String
        case .register:
            return fields.count == 1 && fields[.password] is String
        case .forgotPassword:
            return fields.isEmpty
        }
    }
}
