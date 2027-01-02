#if !os(macOS)
import Foundation

/// A camera entity as the CarPlay Cameras tab lists it.
struct CarPlayCamera: Equatable {
    let serverId: String
    let entityId: String
    let name: String
    let isAvailable: Bool
    var areaName: String?
}
#endif
