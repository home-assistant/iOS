import SwiftUI
import UIKit

/// Where `ToastView` draws the toast, collapsed and expanded, in the coordinates of the screen it covers.
///
/// The toast grows out of the Dynamic Island the way the system's own Dynamic Island expands. On most
/// iPhones that is a pill at the top center. On the outer display of iPhone Duo the camera sits in a top
/// corner, at the top of the vertical bar, and the Dynamic Island grows out of that corner instead, so the
/// toast keeps the camera in its corner and grows from it toward the other side and down.
struct ToastLayout: Equatable {
    enum Island: Equatable {
        /// No Dynamic Island: the toast slides down from above the screen.
        case none
        /// The Dynamic Island at the top center of the screen.
        case topCenter
        /// A round camera in a top corner of the screen, whose Dynamic Island grows out of that corner.
        case corner(camera: CGRect)
    }

    static let cornerRadius: CGFloat = 30
    private static let maxWidth: CGFloat = 400
    private static let contentPadding: CGFloat = 20
    private static let cameraSpacing: CGFloat = 10
    /// Room for the second line of the message and the action's link.
    private static let actionLinkHeight: CGFloat = 40
    /// Height of a toast under a Dynamic Island at the top center, which leaves room below the island.
    private static let islandToastHeight: CGFloat = 100
    /// Room for the second line and the link under that island, which already leaves some above the text.
    private static let islandActionLinkHeight: CGFloat = 30

    private static let islandSize = CGSize(width: 120, height: 36)
    private static let minimumIslandSafeAreaTop: CGFloat = 59
    private static let islandTop: CGFloat = 11
    private static let hiddenTop: CGFloat = -80
    private static let safeAreaSpacing: CGFloat = 10

    private static let largestCornerCameraSize: CGFloat = 60
    private static let lowestCornerCameraTop: CGFloat = 60

    let island: Island
    let collapsed: CGRect
    let expanded: CGRect
    /// Width of the view the toast is laid out in. It can lag behind the screen's while the system
    /// animates the status bar away for the toast.
    private let containerWidth: CGFloat

    /// `safeAreaInsets` are the screen's, by physical edge, and `reservedRegions` the areas the system
    /// reserves over the view the toast is laid out in.
    init(
        safeAreaSize: CGSize,
        safeAreaInsets: UIEdgeInsets,
        reservedRegions: ReservedRegions,
        hasActionLink: Bool
    ) {
        let screenSize = CGSize(
            width: safeAreaSize.width + safeAreaInsets.left + safeAreaInsets.right,
            height: safeAreaSize.height + safeAreaInsets.top + safeAreaInsets.bottom
        )
        let extraHeight = hasActionLink ? Self.actionLinkHeight : 0

        if let camera = Self.cornerCamera(among: reservedRegions.frames, in: reservedRegions.size) {
            // Inset so the camera sits concentric in the toast's corner, which is as far from the side of
            // the screen as from its top.
            let inset = max(Self.cornerRadius - camera.width / 2, 0)
            let margin = camera.minY - inset
            let width = min(screenSize.width - 2 * margin, Self.maxWidth)
            self.island = .corner(camera: camera)
            self.containerWidth = reservedRegions.size.width
            self.collapsed = camera
            self.expanded = CGRect(
                x: camera.midX > containerWidth / 2 ? camera.maxX + inset - width : camera.minX - inset,
                y: margin,
                width: width,
                height: 70 + extraHeight
            )
            return
        }

        self.containerWidth = screenSize.width
        let width = min(safeAreaSize.width - 20, Self.maxWidth)
        let centerX = safeAreaInsets.left + safeAreaSize.width / 2
        if safeAreaInsets.top >= Self.minimumIslandSafeAreaTop {
            let top = Self.islandTop + safeAreaInsets.top - Self.minimumIslandSafeAreaTop
            self.island = .topCenter
            self.collapsed = Self.rect(centerX: centerX, top: top, size: Self.islandSize)
            self.expanded = Self.rect(
                centerX: centerX,
                top: top,
                size: CGSize(
                    width: width,
                    height: Self.islandToastHeight + (hasActionLink ? Self.islandActionLinkHeight : 0)
                )
            )
        } else {
            self.island = .none
            self.collapsed = Self.rect(centerX: centerX, top: Self.hiddenTop, size: Self.islandSize)
            self.expanded = Self.rect(
                centerX: centerX,
                top: safeAreaInsets.top + Self.safeAreaSpacing,
                size: CGSize(width: width, height: 70 + extraHeight)
            )
        }
    }

    /// The `offset` that moves the toast from the top center of the view it is laid out in, where
    /// `ToastView` places it, to `frame`. `offset` mirrors in right-to-left layouts; screen coordinates
    /// don't.
    func offset(of frame: CGRect, layoutDirection: LayoutDirection) -> CGSize {
        let x = frame.midX - containerWidth / 2
        return CGSize(width: layoutDirection == .rightToLeft ? -x : x, height: frame.minY)
    }

    /// Padding around the toast's content. Next to a corner camera, the content steps clear of it.
    func contentInsets(layoutDirection: LayoutDirection) -> EdgeInsets {
        var left = Self.contentPadding
        var right = Self.contentPadding
        if case let .corner(camera) = island {
            if camera.midX > expanded.midX {
                right = expanded.maxX - camera.minX + Self.cameraSpacing
            } else {
                left = camera.maxX - expanded.minX + Self.cameraSpacing
            }
        }
        return layoutDirection == .rightToLeft
            ? EdgeInsets(top: 0, leading: right, bottom: 0, trailing: left)
            : EdgeInsets(top: 0, leading: left, bottom: 0, trailing: right)
    }

    /// The round camera in a top corner of the screen, if there is one, such as the outer camera of iPhone
    /// Duo. A Dynamic Island at the top center, or one on the side in landscape, doesn't count.
    static func cornerCamera(among reservedFrames: [CGRect], in size: CGSize) -> CGRect? {
        reservedFrames.first { frame in
            abs(frame.width - frame.height) < 1
                && frame.width <= largestCornerCameraSize
                && frame.minY <= lowestCornerCameraTop
                && abs(frame.midX - size.width / 2) > size.width / 4
        }
    }

    private static func rect(centerX: CGFloat, top: CGFloat, size: CGSize) -> CGRect {
        CGRect(x: centerX - size.width / 2, y: top, width: size.width, height: size.height)
    }
}

/// The areas the system reserves over a view, such as the camera, in its coordinates.
struct ReservedRegions: Equatable {
    var frames: [CGRect] = []
    var size: CGSize = .zero
}

/// Reports the areas the system reserves over the view it backs.
struct ReservedRegionsReader: UIViewRepresentable {
    @Binding var regions: ReservedRegions

    func makeUIView(context: Context) -> ReaderView {
        ReaderView()
    }

    func updateUIView(_ view: ReaderView, context: Context) {
        view.onChange = { value in
            DispatchQueue.main.async {
                regions = value
            }
        }
    }

    final class ReaderView: UIView {
        var onChange: ((ReservedRegions) -> Void)?
        private var lastReported: ReservedRegions?

        override init(frame: CGRect) {
            super.init(frame: frame)
            isUserInteractionEnabled = false
        }

        @available(*, unavailable)
        required init?(coder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override func layoutSubviews() {
            super.layoutSubviews()
            report()
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            report()
        }

        private func report() {
            let regions = ReservedRegions(frames: activeReservedOcclusionFrames, size: bounds.size)
            guard regions != lastReported, let onChange else { return }
            lastReported = regions
            onChange(regions)
        }
    }
}
