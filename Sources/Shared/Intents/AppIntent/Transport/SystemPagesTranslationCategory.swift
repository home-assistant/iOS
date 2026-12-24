import Foundation

/// The categories of the server's translations (`frontend/get_translations`) the system's pages
/// read: the integrations' names for their system health checks and for their preview features.
///
/// These are the only categories ``SystemPagesAppIntent`` asks for.
public enum SystemPagesTranslationCategory: String, CaseIterable, Sendable {
    case systemHealth = "system_health"
    case previewFeatures = "preview_features"

    /// What the request holds, and nothing else.
    static let messageFields: Set<String> = ["language", "category"]

    /// Whether a request for translations is one the pages send.
    public static func allows(fields: [String: Any]) -> Bool {
        Set(fields.keys) == messageFields && fields["language"] is String
            && (fields["category"] as? String).flatMap(SystemPagesTranslationCategory.init(rawValue:)) != nil
    }
}
