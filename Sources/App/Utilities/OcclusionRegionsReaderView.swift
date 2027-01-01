#if os(iOS)
import Shared
import SwiftUI

/// Reads the system's reserved occlusion regions and reports the horizontal insets that keep content clear of them.
final class OcclusionRegionsReaderView: UIView {
    var onChange: ((EdgeInsets) -> Void)?
    private var lastReported: EdgeInsets?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        backgroundColor = .clear
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    static func horizontalInsets(
        avoiding regions: [CGRect],
        in bounds: CGRect,
        layoutDirection: UIUserInterfaceLayoutDirection
    ) -> EdgeInsets {
        var left: CGFloat = 0
        var right: CGFloat = 0
        for region in regions where region.intersects(bounds) {
            if region.midX > bounds.midX {
                right = max(right, bounds.maxX - region.minX)
            } else {
                left = max(left, region.maxX - bounds.minX)
            }
        }
        return layoutDirection == .rightToLeft
            ? EdgeInsets(top: 0, leading: right, bottom: 0, trailing: left)
            : EdgeInsets(top: 0, leading: left, bottom: 0, trailing: right)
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
        let value = Self.horizontalInsets(
            avoiding: activeReservedOcclusionFrames,
            in: bounds,
            layoutDirection: effectiveUserInterfaceLayoutDirection
        )
        guard value != lastReported else { return }
        lastReported = value
        onChange?(value)
    }
}
#endif
