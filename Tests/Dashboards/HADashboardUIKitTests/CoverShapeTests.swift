@testable import HADashboardUIKit
import Testing

/// How a cover is drawn in its details: by its class, and as slats when its tilt is what is worked.
struct CoverShapeTests {
    // MARK: - Shapes

    @Test(arguments: [
        ("awning", HACoverShape.awning), ("blind", .venetian), ("curtain", .curtain), ("garage", .garage),
        ("gate", .gate), ("shade", .roller), ("shutter", .shutter), ("window", .panel), ("door", .panel),
        ("something_new", .panel),
    ])
    func aCoverIsDrawnByItsClass(deviceClass: String, shape: HACoverShape) {
        #expect(DeviceClass.coverShape(deviceClass, mode: .position) == shape)
        #expect(DeviceClass.coverShape(deviceClass, mode: .tilt) == .slats)
    }

    @Test func aCoverWithNoClassIsAPanel() {
        #expect(DeviceClass.coverShape(nil, mode: .position) == .panel)
    }
}
