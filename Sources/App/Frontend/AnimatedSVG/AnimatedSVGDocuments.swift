import Foundation
import Shared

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
