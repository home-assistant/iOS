import Foundation

public extension HomeAssistantRESTClient {
    /// A file sent as the `file` part of a multipart form (`POST /api/image/upload`).
    struct FormFile: Equatable, Sendable {
        public let data: Data
        public let fileName: String
        public let contentType: String

        public init(data: Data, fileName: String, contentType: String) {
            self.data = data
            self.fileName = fileName
            self.contentType = contentType
        }

        /// The name of the form's part the server reads the file from.
        public static let partName = "file"

        /// A boundary no file's bytes are likely to hold.
        public static func newBoundary() -> String {
            "HomeAssistant-\(UUID().uuidString)"
        }

        /// What a request with this form says its body is.
        public static func contentType(boundary: String) -> String {
            "multipart/form-data; boundary=\(boundary)"
        }

        /// The file's name as a header can carry it: no quote and no line break ends it early.
        public var headerFileName: String {
            fileName
                .replacingOccurrences(of: "\"", with: "%22")
                .components(separatedBy: .newlines).joined(separator: " ")
        }

        /// The form's body: the one part, between the boundary's lines.
        public func multipartBody(boundary: String) -> Data {
            var body = Data()
            body.append(Data("--\(boundary)\r\n".utf8))
            body.append(Data(
                "Content-Disposition: form-data; name=\"\(Self.partName)\"; filename=\"\(headerFileName)\"\r\n".utf8
            ))
            body.append(Data("Content-Type: \(contentType)\r\n\r\n".utf8))
            body.append(data)
            body.append(Data("\r\n--\(boundary)--\r\n".utf8))
            return body
        }
    }
}
