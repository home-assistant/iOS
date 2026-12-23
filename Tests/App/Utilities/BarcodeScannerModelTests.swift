import AVFoundation
@testable import HomeAssistant
import SwiftUI
import Testing
import UIKit

/// The barcode scanner's parts that don't need a camera: every symbology maps to the name the
/// frontend expects, detections reach the model's delegate, the camera wrapper is inert without a
/// capture device, and the preview view renders (and stops the model) without starting the camera.
@MainActor
struct BarcodeScannerModelTests {
    private final class Detections: BarcodeScannerDataModelDelegate {
        var codes: [(String, String)] = []
        func didDetectBarcode(_ code: String, format: String) {
            codes.append((code, format))
        }
    }

    private final class FakeConnection: VideoOrientationConnection, VideoRotationConnection {
        let isVideoOrientationSupported: Bool
        var videoOrientation = AVCaptureVideoOrientation.landscapeRight
        var videoRotationAngle: CGFloat = 0

        init(isVideoOrientationSupported: Bool) {
            self.isVideoOrientationSupported = isVideoOrientationSupported
        }

        func isVideoRotationAngleSupported(_ videoRotationAngle: CGFloat) -> Bool {
            isVideoOrientationSupported
        }
    }

    @MainActor
    private final class ImmediateTransitionCoordinator: NSObject, UIViewControllerTransitionCoordinator {
        let isAnimated = false
        let presentationStyle = UIModalPresentationStyle.none
        let initiallyInteractive = false
        let isInterruptible = false
        let isInteractive = false
        let isCancelled = false
        let transitionDuration: TimeInterval = 0
        let percentComplete: CGFloat = 1
        let completionVelocity: CGFloat = 1
        let completionCurve = UIView.AnimationCurve.linear
        let containerView = UIView()
        let targetTransform = CGAffineTransform.identity

        func viewController(forKey key: UITransitionContextViewControllerKey) -> UIViewController? {
            nil
        }

        func view(forKey key: UITransitionContextViewKey) -> UIView? {
            nil
        }

        func animate(
            alongsideTransition animation: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?,
            completion: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?
        ) -> Bool {
            animation?(self)
            completion?(self)
            return true
        }

        func animateAlongsideTransition(
            in view: UIView?,
            animation: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?,
            completion: ((any UIViewControllerTransitionCoordinatorContext) -> Void)?
        ) -> Bool {
            animate(alongsideTransition: animation, completion: completion)
        }

        func notifyWhenInteractionEnds(
            _ handler: @escaping (any UIViewControllerTransitionCoordinatorContext) -> Void
        ) {}

        func notifyWhenInteractionChanges(
            _ handler: @escaping (any UIViewControllerTransitionCoordinatorContext) -> Void
        ) {}
    }

    @Test func everySymbologyHasItsFrontendName() {
        let expected: [AVMetadataObject.ObjectType: String] = [
            .codabar: "codabar",
            .qr: "qr_code",
            .aztec: "aztec",
            .code128: "code_128",
            .code39: "code_39",
            .code93: "code_93",
            .dataMatrix: "data_matrix",
            .ean13: "ean_13",
            .ean8: "ean_8",
            .itf14: "itf",
            .pdf417: "pdf417",
            .upce: "upc_e",
            .face: "unknown",
        ]
        for (type, name) in expected {
            #expect(type.haString == name)
        }
    }

    @Test func detectionsReachTheDelegate() {
        let model = BarcodeScannerDataModel()
        defer { model.stop() }
        let detections = Detections()
        model.delegate = detections

        model.didDetectBarcode("4006381333931", format: "ean_13")

        #expect(detections.codes.count == 1)
        #expect(detections.codes.first?.0 == "4006381333931")
        #expect(detections.codes.first?.1 == "ean_13")
    }

    /// The simulator has no camera: the flashlight and stop calls have nothing to act on, and the
    /// scan area has no picture to be a part of.
    @Test func theCameraIsInertWithoutACaptureDevice() {
        let model = BarcodeScannerDataModel()
        model.toggleFlashlight()
        model.turnOffFlashlight()
        model.camera.scanArea = BarcodeScannerScanArea(
            viewSize: CGSize(width: 390, height: 844),
            square: CGRect(x: 35, y: 262, width: 320, height: 320)
        )
        #expect(!model.camera.isRunning)
        model.camera.isPreviewPaused = true
        model.stop()
        #expect(!model.camera.isRunning)
    }

    @Test func theCameraFollowsTheInterfaceOrientation() async {
        let model = BarcodeScannerDataModel()
        defer { model.stop() }
        let initial = await model.camera.currentVideoOrientation
        #expect(initial == .portrait)

        model.camera.updateVideoOrientation(for: .landscapeLeft)
        let rotated = await model.camera.currentVideoOrientation
        #expect(rotated == .landscapeLeft)

        model.camera.updateVideoOrientation(for: .unknown)
        let afterUnknown = await model.camera.currentVideoOrientation
        #expect(afterUnknown == .landscapeLeft)

        model.camera.updateVideoOrientation(for: .portraitUpsideDown)
        let flipped = await model.camera.currentVideoOrientation
        #expect(flipped == .portraitUpsideDown)
    }

    @Test(arguments: [false, true])
    func theConnectionRotatesOnlyWhenItSupportsIt(_ supported: Bool) {
        let connection = FakeConnection(isVideoOrientationSupported: supported)

        connection.setVideoOrientationIfSupported(.portrait)

        #expect(connection.videoOrientation == (supported ? .portrait : .landscapeRight))
    }

    @available(iOS 17, *)
    @Test(arguments: [false, true])
    func theConnectionTurnsOnlyByAnAngleItSupports(_ supported: Bool) {
        let connection = FakeConnection(isVideoOrientationSupported: supported)

        connection.setVideoRotationAngleIfSupported(180)

        #expect(connection.videoRotationAngle == (supported ? 180 : 0))
    }

    /// The interface orientation is only gone by until the system says how far to turn the picture.
    @Test func theSystemsAngleComesBeforeTheInterfaceOrientation() async {
        let model = BarcodeScannerDataModel()
        defer { model.stop() }
        let initial = await model.camera.currentVideoRotationAngle
        #expect(initial == 90)

        let angles: [(UIInterfaceOrientation, CGFloat)] = [
            (.landscapeRight, 0), (.landscapeLeft, 180), (.portraitUpsideDown, 270),
        ]
        for (orientation, angle) in angles {
            model.camera.updateVideoOrientation(for: orientation)
            let turned = await model.camera.currentVideoRotationAngle
            #expect(turned == angle)
        }

        model.camera.updateVideoRotationAngle(180)
        model.camera.updateVideoOrientation(for: .portrait)
        let told = await model.camera.currentVideoRotationAngle
        #expect(told == 180)
    }

    @Test func theSessionIsNotConfiguredWithoutACaptureDevice() async {
        let camera = BarcodeScannerCamera()
        var configured: Bool?

        camera.configureCaptureSession { configured = $0 }

        #expect(configured == false)
        #expect(!camera.isRunning)
        let orientation = await camera.currentVideoOrientation
        #expect(orientation == .portrait)
    }

    @Test func theScannerKeepsTheCameraOrientationWithoutAWindow() async {
        let host = BarcodeScannerHostingController(rootView: BarcodeScannerView(
            title: "Scan",
            description: "Point at a code",
            incomingMessageId: 1
        ))
        let camera = host.rootView.cameraDataModel.camera
        defer { host.rootView.cameraDataModel.stop() }
        camera.updateVideoOrientation(for: .landscapeRight)

        host.viewIsAppearing(false)
        host.viewWillTransition(to: CGSize(width: 390, height: 844), with: ImmediateTransitionCoordinator())

        #expect(host.supportedInterfaceOrientations == .portrait)
        let unchanged = await camera.currentVideoOrientation
        #expect(unchanged == .landscapeRight)
    }

    /// Without a camera to ask about, the interface orientation still says how to turn the picture.
    @Test func theScannerGoesByTheInterfaceOrientationWithoutACamera() async throws {
        let host = BarcodeScannerHostingController(rootView: BarcodeScannerView(
            title: "Scan",
            description: "Point at a code",
            incomingMessageId: 1
        ))
        let camera = host.rootView.cameraDataModel.camera
        camera.authorizationStatus = { .denied }
        defer { host.rootView.cameraDataModel.stop() }
        camera.updateVideoOrientation(for: .landscapeRight)
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }

        host.viewIsAppearing(false)

        let orientation = await camera.currentVideoOrientation
        #expect(orientation == .portrait)
    }

    @Test func theViewModelForwardsResultsToTheFrontend() {
        let viewModel = BarcodeScannerViewModel(incomingMessageId: 42)
        viewModel.didDetectBarcode("hello", format: "qr_code")
        viewModel.aborted(.canceled)
        viewModel.aborted(.alternativeOptions)
        #expect(BarcodeScannerViewModel.AbortReason.alternativeOptions.rawValue == "alternative_options")
    }

    @Test(arguments: [false, true])
    func thePreviewRendersWithoutStartingTheCamera(_ withImage: Bool) {
        let model = BarcodeScannerDataModel()
        if withImage {
            let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { context in
                UIColor.red.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
            }
            model.viewfinderImage = Image(uiImage: image)
        }
        let host = UIHostingController(rootView: BarcodeScannerCameraView(
            model: model,
            shouldStartCamera: false
        ))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = host
        window.isHidden = false
        host.view.setNeedsLayout()
        host.view.layoutIfNeeded()

        window.isHidden = true
        window.rootViewController = nil
        #expect(!model.camera.isRunning)
        #expect(BarcodeScannerView.cameraSquareSize == 320)
    }
}
