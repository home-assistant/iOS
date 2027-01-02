#if os(tvOS)
@testable import HADashboardTVKit
import Testing
import UIKit

@MainActor
struct TVFittedPictureTests {
    private let square = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).image { _ in }

    @Test func aPictureKeepsItsOwnShape() {
        #expect(TVFittedPicture.shape(of: square, aspectRatio: nil) == 1)
    }

    @Test func theCardsShapeComesFirst() {
        #expect(TVFittedPicture.shape(of: square, aspectRatio: 2) == 2)
    }

    @Test func aPictureOnItsWayHasTheShapeOfAScreen() {
        let screen: CGFloat = 16 / 9
        #expect(TVFittedPicture.shape(of: nil, aspectRatio: nil) == screen)
    }
}
#endif
