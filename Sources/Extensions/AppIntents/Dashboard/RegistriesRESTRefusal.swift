import Foundation

/// Why ``RegistriesRESTAppIntent`` does not send what it was handed.
enum RegistriesRESTRefusal: String, Error, CaseIterable {
    /// A file handed to an endpoint that takes none.
    case unexpectedFile = "unexpected_file"
    /// No file, an empty one, one too large, or one of a kind the server does not take.
    case invalidFile = "invalid_file"
}
