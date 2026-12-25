import Foundation

public extension HomeAssistantRESTClient {
    /// A file of this device sent as the `file` part of a multipart form, from where it is: a backup
    /// can be larger than the memory (`POST /api/backup/upload`).
    struct FormUpload: Equatable, Sendable {
        public let file: URL
        public let fileName: String
        public let contentType: String

        public init(file: URL, fileName: String, contentType: String) {
            self.file = file
            self.fileName = fileName
            self.contentType = contentType
        }

        /// How much of the file is in memory at once.
        static let chunkSize = 1024 * 1024

        /// Writes the form's body to a file, a part of this one at a time.
        public func writeMultipartBody(boundary: String, to destination: URL) throws {
            let source = try FileHandle(forReadingFrom: file)
            defer { try? source.close() }
            try FormFile.head(boundary: boundary, fileName: fileName, contentType: contentType).write(to: destination)
            let body = try FileHandle(forWritingTo: destination)
            defer { try? body.close() }
            try body.seekToEnd()
            while try autoreleasepool(invoking: { try Self.copyChunk(from: source, to: body) }) {
                try Task.checkCancellation()
            }
            try body.write(contentsOf: FormFile.tail(boundary: boundary))
        }

        /// Copies the next part, and says whether there was one.
        private static func copyChunk(from source: FileHandle, to body: FileHandle) throws -> Bool {
            guard let chunk = try source.read(upToCount: chunkSize), !chunk.isEmpty else {
                return false
            }
            try body.write(contentsOf: chunk)
            return true
        }
    }
}
