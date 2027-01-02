import Shared
import SwiftUI

/// Plays an animated SVG bundled with the app, natively (see `AnimatedSVGLayerView`). Used for the
/// loading logo on `HomeAssistantStandByView`.
///
/// To update the animation, replace the `.svg` resource with a new export (SVGator, "CSS" animation
/// type). `AnimatedSVGFidelityTests` then checks it renders the way WebKit renders it; an export
/// using a feature the renderer doesn't support fails `SVGParser` instead of rendering wrong, and
/// renders nothing here, leaving whatever sits behind the view (the static logo) visible.
struct AnimatedSVGView {
    /// Name of the `.svg` resource in the main bundle (without extension).
    let resourceName: String

    @MainActor
    private func makeView() -> PlatformView {
        guard let document = AnimatedSVGDocuments.document(named: resourceName) else {
            return PlatformView()
        }
        return AnimatedSVGLayerView(document: document)
    }
}

#if os(macOS)
extension AnimatedSVGView: NSViewRepresentable {
    func makeNSView(context: Context) -> NSView {
        makeView()
    }

    func updateNSView(_ nsView: NSView, context: Context) {}
}
#else
extension AnimatedSVGView: UIViewRepresentable {
    func makeUIView(context: Context) -> UIView {
        makeView()
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}
#endif

#Preview {
    AnimatedSVGView(resourceName: HomeAssistantStandByView.loadingLogoResourceName)
        .frame(width: 110, height: 110)
}
