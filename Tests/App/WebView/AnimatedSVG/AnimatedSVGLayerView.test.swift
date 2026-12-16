@testable import HomeAssistant
import Testing
import UIKit

@MainActor
struct AnimatedSVGLayerViewTests {
    private let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))

    @Test func startsAnimatingOnceInAWindow() throws {
        let view = try makeView()
        #expect(view.hasAnimations)
        #expect(!view.isAnimating, "Nothing should run before the view is on screen")

        window.addSubview(view)

        #expect(view.isAnimating)
    }

    @Test func reduceMotionShowsTheFirstFrameInstead() throws {
        let view = try makeView(reduceMotion: true)
        window.addSubview(view)
        #expect(!view.isAnimating)
    }

    /// Core Animation drops running animations when the app is suspended.
    @Test func returningToTheForegroundRestartsDroppedAnimations() throws {
        let view = try makeView()
        window.addSubview(view)
        removeAllAnimations(in: view.layer)
        #expect(!view.isAnimating, "Precondition: animations dropped")

        NotificationCenter.default.post(name: UIApplication.willEnterForegroundNotification, object: nil)

        #expect(view.isAnimating)
    }

    @Test func reattachingRestartsDroppedAnimations() throws {
        let view = try makeView()
        window.addSubview(view)
        view.removeFromSuperview()
        removeAllAnimations(in: view.layer)

        window.addSubview(view)

        #expect(view.isAnimating)
    }

    @Test func missingResourceHasNoDocument() {
        #expect(AnimatedSVGDocuments.document(named: "no-such-animated-svg") == nil)
    }

    @Test func bundledLogoHasADocument() {
        #expect(AnimatedSVGDocuments.document(named: HomeAssistantStandByView.loadingLogoResourceName) != nil)
    }

    private func makeView(reduceMotion: Bool = false) throws -> AnimatedSVGLayerView {
        let url = try #require(Bundle.main.url(
            forResource: HomeAssistantStandByView.loadingLogoResourceName,
            withExtension: "svg"
        ))
        let view = try AnimatedSVGLayerView(document: SVGParser.parse(contentsOf: url), reduceMotion: { reduceMotion })
        view.frame = window.bounds
        return view
    }

    private func removeAllAnimations(in layer: CALayer) {
        layer.removeAllAnimations()
        for sublayer in layer.sublayers ?? [] {
            removeAllAnimations(in: sublayer)
        }
    }
}
