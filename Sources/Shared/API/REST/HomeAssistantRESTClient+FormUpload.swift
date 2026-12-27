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

        /// Writes the form's body to a file, a part of this one at a time, letting other work run
        /// after each part. It takes as much storage as the file, until the upload is done.
        public func writeMultipartBody(boundary: String, to destination: URL) async throws {
            try await writeMultipartBody(
                boundary: boundary,
                to: destination,
                availableStorage: Self.availableStorage(at: destination.deletingLastPathComponent())
            )
        }

        func writeMultipartBody(boundary: String, to destination: URL, availableStorage: Int64?) async throws {
            let head = FormFile.head(boundary: boundary, fileName: fileName, contentType: contentType)
            let tail = FormFile.tail(boundary: boundary)
            try Self.requireStorage(
                for: file.resourceValues(forKeys: [.fileSizeKey]).fileSize.map { Int64($0 + head.count + tail.count) },
                available: availableStorage
            )
            let source = try FileHandle(forReadingFrom: file)
            defer { try? source.close() }
            try head.write(to: destination)
            let body = try FileHandle(forWritingTo: destination)
            defer { try? body.close() }
            try body.seekToEnd()
            while try autoreleasepool(invoking: { try Self.copyChunk(from: source, to: body) }) {
                try Task.checkCancellation()
                await Task.yield()
            }
            try body.write(contentsOf: tail)
        }

        /// Fails before anything is copied when the form would not fit. What is not known is not held
        /// against it: the copy fails by itself when the storage is full.
        static func requireStorage(for size: Int64?, available: Int64?) throws {
            if let size, let available, size > available {
                throw CocoaError(.fileWriteOutOfSpace)
            }
        }

        /// How much can be stored for something the user asked for; `nil` when the system doesn't say.
        private static func availableStorage(at folder: URL) -> Int64? {
            #if os(iOS)
            let key = URLResourceKey.volumeAvailableCapacityForImportantUsageKey
            let available = try? folder.resourceValues(forKeys: [key]).volumeAvailableCapacityForImportantUsage
            #if targetEnvironment(simulator)
            // A simulator always says nothing is available.
            return available.flatMap { $0 > 0 ? $0 : nil }
            #else
            return available
            #endif
            #else
            return nil
            #endif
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
