#if canImport(UIKit)
import UIKit

/// The display CarPlay draws on: a car's, or a HomeView.
public enum CarPlayDisplay {
    /// Pixels to a point there, or `nil` when it isn't known. It isn't the phone's: icons drawn for the
    /// phone have more pixels than the display shows, all of which CarPlay compresses on the main thread.
    public private(set) static var scale: CGFloat?

    static var scaleOrDefault: CGFloat {
        scale ?? UIGraphicsImageRendererFormat.preferred().scale
    }

    /// - Parameter scale: 0 when CarPlay doesn't know, which leaves the phone's in use.
    public static func connect(scale: CGFloat) {
        self.scale = scale > 0 ? scale : nil
    }
}
#endif
