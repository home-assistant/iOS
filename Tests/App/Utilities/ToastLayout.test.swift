@testable import Shared
import SwiftUI
import Testing
import UIKit

@MainActor
struct ToastLayoutTests {
    /// The outer display of iPhone Duo: a vertical bar on the right and the camera in the top-right corner,
    /// which the system reserves along with the top of the vertical bar.
    private let duoCamera = CGRect(x: 400, y: 30, width: 36, height: 36)
    private var duoRegions: ReservedRegions {
        ReservedRegions(frames: [duoCamera, CGRect(x: 382, y: 0, width: 84, height: 82)], size: duoScreen)
    }

    private let duoScreen = CGSize(width: 466, height: 678)
    private let duoSafeAreaSize = CGSize(width: 382, height: 644)
    private let duoSafeAreaInsets = UIEdgeInsets(top: 0, left: 0, bottom: 34, right: 84)

    @Test func dynamicIslandToastGrowsOutOfThePillAtTheTopCenter() {
        let layout = ToastLayout(
            safeAreaSize: CGSize(width: 393, height: 758),
            safeAreaInsets: UIEdgeInsets(top: 62, left: 0, bottom: 32, right: 0),
            reservedRegions: ReservedRegions(),
            hasActionLink: false
        )

        #expect(layout.island == .topCenter)
        #expect(layout.collapsed == CGRect(x: 136.5, y: 14, width: 120, height: 36))
        #expect(layout.expanded == CGRect(x: 10, y: 14, width: 373, height: 100))
        #expect(layout.offset(of: layout.expanded, layoutDirection: .leftToRight) == CGSize(width: 0, height: 14))
        #expect(layout.contentInsets(layoutDirection: .leftToRight) == EdgeInsets(
            top: 0,
            leading: 20,
            bottom: 0,
            trailing: 20
        ))
    }

    @Test func dynamicIslandToastWithAnActionLinkIsTaller() {
        let layout = ToastLayout(
            safeAreaSize: CGSize(width: 393, height: 758),
            safeAreaInsets: UIEdgeInsets(top: 62, left: 0, bottom: 32, right: 0),
            reservedRegions: ReservedRegions(),
            hasActionLink: true
        )

        #expect(layout.expanded == CGRect(x: 10, y: 14, width: 373, height: 130))
    }

    @Test func toastWithoutDynamicIslandSlidesDownCenteredInTheSafeArea() {
        let layout = ToastLayout(
            safeAreaSize: CGSize(width: 382, height: 644),
            safeAreaInsets: UIEdgeInsets(top: 20, left: 0, bottom: 0, right: 84),
            reservedRegions: ReservedRegions(),
            hasActionLink: true
        )

        #expect(layout.island == .none)
        #expect(layout.collapsed == CGRect(x: 131, y: -80, width: 120, height: 36))
        #expect(layout.expanded == CGRect(x: 10, y: 30, width: 362, height: 110))
        #expect(layout.offset(of: layout.expanded, layoutDirection: .leftToRight) == CGSize(width: -42, height: 30))
        #expect(layout.offset(of: layout.expanded, layoutDirection: .rightToLeft) == CGSize(width: 42, height: 30))
    }

    @Test func duoToastGrowsOutOfTheCornerCamera() {
        let layout = ToastLayout(
            safeAreaSize: duoSafeAreaSize,
            safeAreaInsets: duoSafeAreaInsets,
            reservedRegions: duoRegions,
            hasActionLink: false
        )

        #expect(layout.island == .corner(camera: duoCamera))
        #expect(layout.collapsed == duoCamera)
        // The camera sits concentric in the toast's top-right corner, as far from the top as from the side.
        #expect(layout.expanded == CGRect(x: 48, y: 18, width: 400, height: 70))
        #expect(layout.offset(of: layout.collapsed, layoutDirection: .leftToRight) == CGSize(width: 185, height: 30))
        #expect(layout.offset(of: layout.expanded, layoutDirection: .leftToRight) == CGSize(width: 15, height: 18))
        // The camera stays on the same side in right-to-left layouts.
        #expect(layout.offset(of: layout.expanded, layoutDirection: .rightToLeft) == CGSize(width: -15, height: 18))
    }

    @Test func duoToastWithAnActionLinkIsTaller() {
        let layout = ToastLayout(
            safeAreaSize: duoSafeAreaSize,
            safeAreaInsets: duoSafeAreaInsets,
            reservedRegions: duoRegions,
            hasActionLink: true
        )

        #expect(layout.expanded == CGRect(x: 48, y: 18, width: 400, height: 110))
    }

    @Test func duoToastStaysOnTheCameraWhileTheStatusBarAnimatesAway() {
        var regions = duoRegions
        regions.size.width = 448
        let layout = ToastLayout(
            safeAreaSize: duoSafeAreaSize,
            safeAreaInsets: duoSafeAreaInsets,
            reservedRegions: regions,
            hasActionLink: false
        )

        #expect(layout.expanded == CGRect(x: 48, y: 18, width: 400, height: 70))
        #expect(layout.offset(of: layout.expanded, layoutDirection: .leftToRight) == CGSize(width: 24, height: 18))
    }

    @Test func duoToastContentStepsClearOfTheCameraInEitherLayoutDirection() {
        let layout = ToastLayout(
            safeAreaSize: duoSafeAreaSize,
            safeAreaInsets: duoSafeAreaInsets,
            reservedRegions: duoRegions,
            hasActionLink: false
        )

        #expect(layout.contentInsets(layoutDirection: .leftToRight) == EdgeInsets(
            top: 0,
            leading: 20,
            bottom: 0,
            trailing: 58
        ))
        #expect(layout.contentInsets(layoutDirection: .rightToLeft) == EdgeInsets(
            top: 0,
            leading: 58,
            bottom: 0,
            trailing: 20
        ))
    }

    @Test func toastGrowsOutOfACameraInTheTopLeftCorner() {
        let camera = CGRect(x: 30, y: 30, width: 36, height: 36)
        let layout = ToastLayout(
            safeAreaSize: CGSize(width: 382, height: 644),
            safeAreaInsets: UIEdgeInsets(top: 0, left: 84, bottom: 34, right: 0),
            reservedRegions: ReservedRegions(frames: [camera], size: duoScreen),
            hasActionLink: false
        )

        #expect(layout.island == .corner(camera: camera))
        #expect(layout.expanded == CGRect(x: 18, y: 18, width: 400, height: 70))
        #expect(layout.contentInsets(layoutDirection: .leftToRight) == EdgeInsets(
            top: 0,
            leading: 58,
            bottom: 0,
            trailing: 20
        ))
    }

    @Test func onlyARoundCameraInATopCornerCounts() {
        let screen = CGSize(width: 393, height: 852)
        let notCorner: [CGRect] = [
            // The Dynamic Island at the top center.
            CGRect(x: 134, y: 11, width: 125, height: 37),
            // A round camera at the top center.
            CGRect(x: 178, y: 14, width: 37, height: 37),
            // The Dynamic Island on the side in landscape.
            CGRect(x: 11, y: 134, width: 37, height: 125),
            // The top of the vertical bar.
            CGRect(x: 309, y: 0, width: 84, height: 174),
            // A round camera in a bottom corner.
            CGRect(x: 340, y: 790, width: 37, height: 37),
        ]

        #expect(ToastLayout.cornerCamera(among: notCorner, in: screen) == nil)
        #expect(ToastLayout.cornerCamera(among: notCorner + [duoCamera], in: duoScreen) == duoCamera)
    }

    @Test func readerStaysOutOfTheWayAndReportsChangesOnce() {
        let view = ReservedRegionsReader.ReaderView(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        var reported: [ReservedRegions] = []
        view.onChange = { reported.append($0) }
        #expect(!view.isUserInteractionEnabled)

        view.layoutSubviews()
        view.layoutSubviews()
        view.frame.size.width = 400
        view.layoutSubviews()

        #expect(reported == [
            ReservedRegions(frames: [], size: CGSize(width: 390, height: 844)),
            ReservedRegions(frames: [], size: CGSize(width: 400, height: 844)),
        ])
    }
}
