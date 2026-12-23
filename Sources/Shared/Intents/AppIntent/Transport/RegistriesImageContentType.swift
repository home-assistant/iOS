import Foundation

/// The kinds of picture the server takes at `image/upload`, by their MIME type: the only ones
/// ``RegistriesRESTAppIntent`` uploads.
public enum RegistriesImageContentType: String, CaseIterable, Sendable {
    case png = "image/png"
    case jpeg = "image/jpeg"
    case gif = "image/gif"
}
