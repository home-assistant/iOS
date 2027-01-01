import CoreTransferable
import UniformTypeIdentifiers

/// A camera's still as it is when it is shared, fetched only then: what the frontend's "Download
/// snapshot" saves (`downloadCameraSnapshot`). The system's share sheet saves it to the photos,
/// or sends it on.
struct DashboardCameraSnapshot: Transferable {
    /// Fetches the still; `nil` when the camera gives none.
    let load: @Sendable () async -> Data?

    /// What the share sheet is told when the camera gives no picture.
    struct Unavailable: Error {}

    static var transferRepresentation: some TransferRepresentation {
        DataRepresentation(exportedContentType: .jpeg) { snapshot in
            guard let data = await snapshot.load() else {
                throw Unavailable()
            }
            return data
        }
    }
}
