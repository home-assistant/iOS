import Foundation
@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

@MainActor
struct OcclusionRegionsReaderTests {
    private final class FakeRegion: NSObject {
        @objc let isActive: Bool
        @objc let frame: CGRect

        init(active: Bool, frame: CGRect) {
            self.isActive = active
            self.frame = frame
        }
    }

    /// Stands in for `UIViewReservedRegionKind`, handing out the occlusion kind.
    @objc(HATestReservedRegionKind)
    private final class FakeRegionKind: NSObject {
        @objc class func occlusionRegionKind() -> NSString {
            "occlusion"
        }
    }

    /// Stands in for a view that reports its reserved regions, remembering the kind it was asked for.
    private final class FakeRegionsReporter: NSObject {
        let regions: [NSObject]
        private(set) var requestedKinds: [String] = []

        init(regions: [NSObject]) {
            self.regions = regions
        }

        @objc func reservedRegionsOfKind(_ kind: NSString) -> NSArray {
            requestedKinds.append(kind as String)
            return regions as NSArray
        }
    }

    private let bounds = CGRect(x: 0, y: 0, width: 678, height: 80)

    @Test("A cutout reaching in from the trailing side pushes content off that side only")
    func trailingCutout() {
        let camera = CGRect(x: 595, y: 20, width: 83, height: 83)
        let insets = OcclusionRegionsReaderView.horizontalInsets(
            avoiding: [camera],
            in: bounds,
            layoutDirection: .leftToRight
        )
        #expect(insets.trailing == 83)
        #expect(insets.leading == 0)
    }

    @Test("A cutout on the leading side pushes content off the leading side")
    func leadingCutout() {
        let camera = CGRect(x: -10, y: 0, width: 50, height: 50)
        let insets = OcclusionRegionsReaderView.horizontalInsets(
            avoiding: [camera],
            in: bounds,
            layoutDirection: .leftToRight
        )
        #expect(insets.leading == 40)
        #expect(insets.trailing == 0)
    }

    @Test("In a right-to-left layout a cutout on the right is the leading side")
    func rightToLeftLayout() {
        let camera = CGRect(x: 595, y: 20, width: 83, height: 83)
        let insets = OcclusionRegionsReaderView.horizontalInsets(
            avoiding: [camera],
            in: bounds,
            layoutDirection: .rightToLeft
        )
        #expect(insets.leading == 83)
        #expect(insets.trailing == 0)
    }

    @Test("Cutouts outside the view, and the largest of several, are handled")
    func nonIntersectingAndMultiple() {
        let above = CGRect(x: 595, y: -200, width: 83, height: 83)
        let none = OcclusionRegionsReaderView.horizontalInsets(
            avoiding: [above],
            in: bounds,
            layoutDirection: .leftToRight
        )
        #expect(none == EdgeInsets())

        let small = CGRect(x: 640, y: 0, width: 38, height: 38)
        let large = CGRect(x: 595, y: 0, width: 83, height: 83)
        let insets = OcclusionRegionsReaderView.horizontalInsets(
            avoiding: [small, large],
            in: bounds,
            layoutDirection: .leftToRight
        )
        #expect(insets.trailing == 83)
    }

    @Test("Only active regions contribute their frames")
    func activeRegionFrames() {
        let active = CGRect(x: 1, y: 2, width: 3, height: 4)
        let regions: [NSObject] = [
            FakeRegion(active: true, frame: active),
            FakeRegion(active: false, frame: CGRect(x: 9, y: 9, width: 9, height: 9)),
            NSObject(),
        ]
        #expect(UIView.frames(ofActiveReservedRegions: regions) == [active])
    }

    @Test("The occlusion regions come from asking the view for the occlusion kind")
    func occlusionRegionsLookup() {
        let camera = FakeRegion(active: true, frame: CGRect(x: 1, y: 2, width: 3, height: 4))
        let reporter = FakeRegionsReporter(regions: [camera])

        let regions = UIView.reservedOcclusionRegions(of: reporter, kindClassName: "HATestReservedRegionKind")

        if #available(iOS 27.1, *) {
            #expect(regions == [camera])
            #expect(reporter.requestedKinds == ["occlusion"])
        } else {
            #expect(regions.isEmpty)
            #expect(reporter.requestedKinds.isEmpty)
        }
        #expect(UIView.reservedOcclusionRegions(of: reporter, kindClassName: "HANoSuchRegionKind") == [])
        #expect(UIView.reservedOcclusionRegions(of: NSObject(), kindClassName: "HATestReservedRegionKind") == [])
    }

    @Test("The reader stays out of the way and reports once, with nothing to avoid on a flat screen")
    func readerReports() {
        let view = OcclusionRegionsReaderView(frame: bounds)
        var reported: [EdgeInsets] = []
        view.onChange = { reported.append($0) }
        #expect(!view.isUserInteractionEnabled)

        view.layoutSubviews()
        view.layoutSubviews()
        #expect(reported == [EdgeInsets()])
    }
}
