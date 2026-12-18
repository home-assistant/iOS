#if os(iOS)
@testable import HADesignSystem
import HADesignSystemGallery
import SnapshotTesting
import SwiftUI
import Testing

/// Renders every variant of every component in the design system's library, in light and dark.
///
/// One image per component covering all of its variants, rather than one per variant: the recorded
/// picture is then exactly what `ComponentsLibraryView` shows for that component, and a capability
/// added to `DesignSystemComponent.variants` without a matching visual change fails review rather
/// than passing silently.
///
/// References were recorded on an iPhone 17 simulator running iOS 27.0, the one CI pins in
/// `fastlane/lanes/testing.rb`. Other devices and OS versions draw text and shadows slightly differently, so
/// re-record on that pair. To record, set
/// `SNAPSHOT_TESTING_RECORD=all` in the test scheme's environment (or pass `record: .all` below),
/// run the tests once, and run them again without it to confirm the new references.
struct ComponentsGallerySnapshotTests {
    /// Wide enough for the buttons, which cap at `DesignSystem.Button.maxWidth`, without letting
    /// the wrapping variants reflow every time a phone size changes.
    private static let width: CGFloat = 350

    /// Snapshots are captured through the render server, so a little noise between machines is
    /// expected and the comparison is not exact. The same tolerance the app's snapshot tests use.
    private static let precision: Float = 0.96

    private static let timeZone = TimeZone(identifier: "UTC") ?? .gmt

    private static var calendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }()

    /// Components this test cannot capture.
    ///
    /// `AssistVoiceOrbView` is drawn from blurs that the render server composites, so the layer-based
    /// capture used here comes back with only its glyph on a transparent background. Its light
    /// appearance also shifts between OS versions by more than the comparison tolerance allows.
    ///
    /// `HAMap` and the person details, which embed one, draw their tiles from the network, after the
    /// capture. The month calendar is the system's, opened on the current month, so it changes with
    /// the date the test runs on.
    private static let notCapturable: Set<DesignSystemComponent> = [
        .assistVoiceOrb,
        .map,
        .calendarMonth,
        .moreInfoPerson,
    ]

    @MainActor
    @Test(arguments: DesignSystemComponent.allCases)
    func componentVariants(component: DesignSystemComponent) {
        guard !Self.notCapturable.contains(component) else {
            return
        }
        // Drawn in the default colours, whatever palette another test or a host app left behind.
        HAThemeStore.current = nil
        for style in [UIUserInterfaceStyle.light, .dark] {
            assertSnapshot(
                of: ComponentVariantsView(component: component)
                    .padding()
                    .frame(width: Self.width)
                    .background(Color(uiColor: .systemBackground))
                    // Components that format numbers read the environment's locale, and anything
                    // plotting dates — the charts' axis labels — reads its time zone. Pinning both
                    // keeps the recorded images independent of how the recording machine is set up:
                    // otherwise "12.4 %" and "12,4 %", or "2 AM" and "midnight", disagree between
                    // developers and CI.
                    .environment(\.locale, Locale(identifier: "en_US"))
                    .environment(\.timeZone, Self.timeZone)
                    .environment(\.calendar, Self.calendar),
                as: .image(
                    precision: Self.precision,
                    perceptualPrecision: Self.precision,
                    layout: .sizeThatFits,
                    traits: UITraitCollection(userInterfaceStyle: style)
                ),
                named: "\(component.rawValue)-\(style == .light ? "light" : "dark")"
            )
        }
    }
}
#endif
