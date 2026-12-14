import Shared
import SwiftUI

/// Plays an animated SVG bundled with the app, natively (see `AnimatedSVGLayerView`). Used for the
/// loading logo on `HomeAssistantStandByView`.
///
/// To update the animation, replace the `.svg` resource with a new export (SVGator, "CSS" animation
/// type). `AnimatedSVGFidelityTests` then checks it renders the way WebKit renders it; an export
/// using a feature the renderer doesn't support fails `SVGParser` instead of rendering wrong, and
/// renders nothing here, leaving whatever sits behind the view (the static logo) visible.
struct AnimatedSVGView: UIViewRepresentable {
    /// Name of the `.svg` resource in the main bundle (without extension).
    let resourceName: String

    func makeUIView(context: Context) -> UIView {
        guard let document = AnimatedSVGDocuments.document(named: resourceName) else {
            return UIView()
        }
        return AnimatedSVGLayerView(document: document)
    }

    func updateUIView(_ uiView: UIView, context: Context) {}
}

/// Parsed documents by resource name, so each SVG is read and parsed once per launch.
@MainActor
enum AnimatedSVGDocuments {
    private static var cache: [String: SVGDocument?] = [:]

    static func document(named resourceName: String, in bundle: Bundle = .main) -> SVGDocument? {
        if let cached = cache[resourceName] {
            return cached
        }
        let document: SVGDocument?
        do {
            guard let url = bundle.url(forResource: resourceName, withExtension: "svg") else {
                throw SVGParser.Error.invalid("missing resource \(resourceName).svg")
            }
            document = try SVGParser.parse(contentsOf: url)
        } catch {
            Current.Log.error("Can't play animated SVG \(resourceName): \(error)")
            document = nil
        }
        cache[resourceName] = document
        return document
    }
}
