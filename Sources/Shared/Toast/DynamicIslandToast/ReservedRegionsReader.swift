#if !os(macOS)
import SwiftUI
import UIKit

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
#endif
