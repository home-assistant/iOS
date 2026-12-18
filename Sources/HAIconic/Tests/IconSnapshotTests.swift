#if os(iOS)
import HAIconic
import SnapshotTesting
import Testing
import UIKit

/// Icons drawn by the package itself, at fixed sizes and colours, so a new font, a change to how a
/// glyph is laid out in its image, or a change to a brand logo shows up in `__Snapshots__`.
///
/// References were recorded on an iPhone 17 simulator running iOS 27.0, the one CI pins in
/// `fastlane/lanes/testing.rb`. Other devices and OS versions rasterize glyphs slightly differently,
/// so re-record on that pair. To record, run the tests once with `SNAPSHOT_TESTING_RECORD=all` in the
/// test scheme's environment (from the command line, `TEST_RUNNER_SNAPSHOT_TESTING_RECORD=all` in the
/// environment of `xcodebuild test`), then again without it to confirm the new references.
@MainActor
struct IconSnapshotTests {
    /// The comparison allows for a little anti-aliasing noise between machines, nothing more.
    private static let precision: Float = 0.99
    private static let perceptualPrecision: Float = 0.98

    /// Icons from every kind of entity a dashboard shows, in the order of the grid, six to a row.
    private static let representative: [MaterialDesignIcons] = [
        .lightbulbIcon, .lightbulbOnIcon, .thermometerIcon, .waterPercentIcon, .weatherSunnyIcon,
        .weatherPartlyCloudyIcon, .weatherPouringIcon, .weatherSnowyIcon, .homeAssistantIcon, .homeIcon,
        .sofaIcon, .bedIcon, .doorOpenIcon, .doorClosedIcon, .lockIcon, .lockOpenIcon, .garageIcon,
        .windowShutterIcon, .fanIcon, .airConditionerIcon, .powerPlugIcon, .flashIcon, .batteryIcon,
        .wifiIcon, .bluetoothIcon, .cellphoneIcon, .televisionIcon, .speakerIcon, .motionSensorIcon,
        .cctvIcon, .bellIcon, .calendarIcon, .robotVacuumIcon, .cogIcon, .alertCircleIcon, .checkCircleIcon,
    ]

    private static let colors: [UIColor] = [
        .black,
        UIColor(red: 0.85, green: 0.16, blue: 0.11, alpha: 1),
        UIColor(red: 0.01, green: 0.66, blue: 0.96, alpha: 1),
        UIColor(red: 1, green: 0.76, blue: 0.03, alpha: 1),
        UIColor(red: 0.3, green: 0.69, blue: 0.31, alpha: 1),
        UIColor(red: 0.5, green: 0.5, blue: 0.5, alpha: 0.5),
    ]

    init() {
        MaterialDesignIcons.register()
    }

    private static var strategy: Snapshotting<UIImage, UIImage> {
        .image(precision: precision, perceptualPrecision: perceptualPrecision)
    }

    @Test func representativeIcons() {
        let images = Self.representative.map { $0.image(ofSize: CGSize(width: 32, height: 32), color: .black) }
        let rows = stride(from: 0, to: images.count, by: 6).map { Array(images[$0 ..< min($0 + 6, images.count)]) }
        assertSnapshot(of: IconGrid.image(rows: rows, cellSide: 44), as: Self.strategy, named: "grid")
    }

    /// One row per icon, from 12 to 64 points, on a grey square the size of the image.
    @Test func sizes() {
        let sides: [CGFloat] = [12, 16, 24, 32, 48, 64]
        let rows = [MaterialDesignIcons.lightbulbIcon, .thermometerIcon, .homeAssistantIcon].map { icon in
            sides.map { icon.image(ofSize: CGSize(width: $0, height: $0), color: .black) }
        }
        assertSnapshot(
            of: IconGrid.image(rows: rows, cellSide: 72, showsBounds: true),
            as: Self.strategy,
            named: "sizes"
        )
    }

    /// A glyph in an image that is not square is as large as the shorter side, centred across and
    /// drawn from the top.
    @Test func nonSquareSizes() {
        let sizes = [CGSize(width: 48, height: 24), CGSize(width: 24, height: 48), CGSize(width: 64, height: 32)]
        let rows = [MaterialDesignIcons.fanIcon, .garageIcon].map { icon in
            sizes.map { icon.image(ofSize: $0, color: .black) }
        }
        assertSnapshot(
            of: IconGrid.image(rows: rows, cellSide: 72, showsBounds: true),
            as: Self.strategy,
            named: "non-square"
        )
    }

    /// One row per colour, the last half transparent; a row without a colour, which is black text;
    /// and a row in white on black.
    @Test func colours() {
        let icons = [MaterialDesignIcons.lightbulbOnIcon, .powerPlugIcon, .weatherPartlyCloudyIcon, .lockOpenIcon]
        let size = CGSize(width: 32, height: 32)
        var rows = Self.colors.map { color in icons.map { $0.image(ofSize: size, color: color) } }
        rows.append(icons.map { $0.image(ofSize: size, color: nil) })
        assertSnapshot(of: IconGrid.image(rows: rows, cellSide: 44), as: Self.strategy, named: "colours")

        let onDark = [icons.map { $0.image(ofSize: size, color: .white) }]
        assertSnapshot(
            of: IconGrid.image(rows: onDark, cellSide: 44, background: .black),
            as: Self.strategy,
            named: "on-dark"
        )
    }

    /// The insets shrink the image, and the glyph is drawn in what is left at the size of the whole
    /// image. A top inset moves the glyph up, so its top is cut off (the third image).
    @Test func edgeInsets() {
        let insets = [
            UIEdgeInsets.zero,
            UIEdgeInsets(top: 4, left: 4, bottom: 4, right: 4),
            UIEdgeInsets(top: 8, left: 0, bottom: 0, right: 0),
            UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 8),
            UIEdgeInsets(top: 0, left: 0, bottom: 8, right: 0),
        ]
        let row = insets.map {
            MaterialDesignIcons.homeAssistantIcon.image(
                ofSize: CGSize(width: 48, height: 48),
                color: .black,
                edgeInsets: $0
            )
        }
        assertSnapshot(
            of: IconGrid.image(rows: [row], cellSide: 64, showsBounds: true),
            as: Self.strategy,
            named: "edge-insets"
        )
    }

    /// Every brand logo, at three sizes and in black, a colour and white on black.
    @Test func brandIcons() {
        let sides: [CGFloat] = [16, 24, 48]
        let colors: [UIColor] = [.black, UIColor(red: 0.01, green: 0.66, blue: 0.96, alpha: 1)]
        let rows = colors.flatMap { color in
            sides.map { side in
                BrandIcon.allCases.map { $0.image(ofSize: CGSize(width: side, height: side), color: color) }
            }
        }
        assertSnapshot(of: IconGrid.image(rows: rows, cellSide: 56), as: Self.strategy, named: "brand")

        let onDark = [BrandIcon.allCases.map { $0.image(ofSize: CGSize(width: 32, height: 32), color: .white) }]
        assertSnapshot(
            of: IconGrid.image(rows: onDark, cellSide: 56, background: .black),
            as: Self.strategy,
            named: "brand-on-dark"
        )
    }

    /// The settings icon of a row on a phone and on the Mac, which insets the glyph. The icon is a
    /// template, which draws in no colour of its own outside a view, so its pixels are drawn as they are.
    @Test func settingsIcons() {
        let icons = [MaterialDesignIcons.cogIcon, .bellIcon, .squareIcon, .homeAssistantIcon]
        let rows = [UIUserInterfaceIdiom.phone, .mac].map { idiom in
            icons.map {
                $0.settingsIcon(for: UITraitCollection(userInterfaceIdiom: idiom)).withRenderingMode(.alwaysOriginal)
            }
        }
        assertSnapshot(
            of: IconGrid.image(rows: rows, cellSide: 32, showsBounds: true),
            as: Self.strategy,
            named: "settings"
        )
    }

    /// Image views of different sizes, each tinted by its own tint colour.
    @Test func iconImageViews() {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: 240, height: 64))
        container.backgroundColor = .white
        let views: [(MaterialDesignIcons, CGFloat, UIColor)] = [
            (.lightbulbIcon, 24, .black),
            (.thermometerIcon, 32, UIColor(red: 0.85, green: 0.16, blue: 0.11, alpha: 1)),
            (.fanIcon, 40, UIColor(red: 0.01, green: 0.66, blue: 0.96, alpha: 1)),
            (.homeAssistantIcon, 56, UIColor(red: 0.3, green: 0.69, blue: 0.31, alpha: 1)),
        ]
        var x: CGFloat = 4
        for (icon, side, tint) in views {
            let view = IconImageView(frame: CGRect(x: x, y: (64 - side) / 2, width: side, height: side))
            view.tintColor = tint
            view.iconDrawable = icon
            container.addSubview(view)
            x += side + 12
        }
        assertSnapshot(
            of: container,
            as: .image(precision: Self.precision, perceptualPrecision: Self.perceptualPrecision),
            named: "image-views"
        )
    }
}
#endif
