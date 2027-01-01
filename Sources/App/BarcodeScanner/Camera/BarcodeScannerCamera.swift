import AVFoundation
import CoreImage
import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif

protocol BarcodeScannerCameraDelegate: AnyObject {
    func didDetectBarcode(_ code: String, format: String)
}

final class BarcodeScannerCamera: NSObject, @unchecked Sendable {
    private let captureSession = AVCaptureSession()
    private var isCaptureSessionConfigured = false
    private var deviceInput: AVCaptureDeviceInput?
    private var videoOutput: AVCaptureVideoDataOutput?
    private var videoOrientation: AVCaptureVideoOrientation = .portrait
    /// How far to turn the picture, as the system says it. `nil` where it does not, and the interface
    /// orientation is used instead.
    private var videoRotationAngle: CGFloat?
    private let metadataOutput = AVCaptureMetadataOutput()
    private var sessionQueue: DispatchQueue!
    private let feedbackGenerator = UINotificationFeedbackGenerator()
    private var allBackCaptureDevices: [AVCaptureDevice] {
        AVCaptureDevice.DiscoverySession(
            deviceTypes: Self.backCaptureDeviceTypes,
            mediaType: .video,
            position: .back
        ).devices
    }

    #if os(macOS)
    /// A Mac has no multi-lens cameras.
    private static let backCaptureDeviceTypes: [AVCaptureDevice.DeviceType] = [.builtInWideAngleCamera]
    #else
    private static let backCaptureDeviceTypes: [AVCaptureDevice.DeviceType] = [
        .builtInTripleCamera,
        .builtInDualCamera,
        .builtInWideAngleCamera,
    ]
    #endif

    /// Where on the screen codes are looked for. The whole picture until it is known.
    var scanArea: BarcodeScannerScanArea? {
        didSet {
            guard let scanArea, scanArea != oldValue else { return }
            sessionQueue.async { [self] in
                sessionScanArea = scanArea
                applyScanArea()
            }
        }
    }

    /// The scan area as the session queue knows it.
    private var sessionScanArea: BarcodeScannerScanArea?

    private var availableCaptureDevices: [AVCaptureDevice] {
        allBackCaptureDevices
            .filter(\.isConnected)
            .filter({ !$0.isSuspended })
    }

    private(set) var captureDevice: AVCaptureDevice? {
        didSet {
            guard let captureDevice else { return }
            Current.Log.info("Using capture device: \(captureDevice.localizedName)")
            sessionQueue.async {
                self.updateSessionForCaptureDevice(captureDevice)
            }
        }
    }

    /// Last time a barcode was detected
    private var lastDetection: Date?

    weak var delegate: BarcodeScannerCameraDelegate?

    var isRunning: Bool {
        captureSession.isRunning
    }

    private var addToPhotoStream: ((AVCapturePhoto) -> Void)?

    private var addToPreviewStream: ((CIImage) -> Void)?

    var isPreviewPaused = false

    /// Where camera access is read and asked for. Replaceable so tests never raise the system prompt.
    var authorizationStatus: () -> AVAuthorizationStatus = { AVCaptureDevice.authorizationStatus(for: .video) }
    var requestAccess: () async -> Bool = { await AVCaptureDevice.requestAccess(for: .video) }

    lazy var previewStream: AsyncStream<CIImage>? = AsyncStream { continuation in
        addToPreviewStream = { [weak self] ciImage in
            guard let self else { return }
            if !isPreviewPaused {
                continuation.yield(ciImage)
            }
        }
    }

    override init() {
        super.init()
        self.sessionQueue = DispatchQueue(label: "session queue")
        self.captureDevice = availableCaptureDevices.first ?? AVCaptureDevice.default(for: .video)

        feedbackGenerator.prepare()
    }

    func configureCaptureSession(completionHandler: (_ success: Bool) -> Void) {
        var success = false

        captureSession.beginConfiguration()

        defer {
            applyVideoOrientation()
            self.captureSession.commitConfiguration()
            completionHandler(success)
        }

        guard
            let captureDevice,
            let deviceInput = try? AVCaptureDeviceInput(device: captureDevice) else {
            Current.Log.error("Failed to obtain video input.")
            return
        }

        let videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "VideoDataOutputQueue"))

        guard captureSession.canAddInput(deviceInput) else {
            Current.Log.error("Unable to add device input to capture session.")
            return
        }
        guard captureSession.canAddOutput(videoOutput) else {
            Current.Log.error("Unable to add video output to capture session.")
            return
        }

        guard captureSession.canAddOutput(metadataOutput) else {
            Current.Log.error("Unable to add metadata output to capture session.")
            return
        }

        captureSession.addInput(deviceInput)
        captureSession.addOutput(videoOutput)
        captureSession.addOutput(metadataOutput)

        metadataOutput.setMetadataObjectsDelegate(self, queue: DispatchQueue.main)

        var metadataObjectTypes: [AVMetadataObject.ObjectType] = [
            .qr,
            .aztec,
            .code128,
            .code39,
            .code93,
            .dataMatrix,
            .ean13,
            .ean8,
            .itf14,
            .pdf417,
            .upce,
        ]

        metadataObjectTypes.append(.codabar)

        #if os(macOS)
        // Asking for a type the output cannot produce raises, and not every Mac camera offers them all.
        let availableTypes = metadataOutput.availableMetadataObjectTypes
        metadataObjectTypes = metadataObjectTypes.filter { availableTypes.contains($0) }
        #endif

        metadataOutput.metadataObjectTypes = metadataObjectTypes

        self.deviceInput = deviceInput
        self.videoOutput = videoOutput

        isCaptureSessionConfigured = true

        success = true
    }

    private func checkAuthorization() async -> Bool {
        switch authorizationStatus() {
        case .authorized:
            Current.Log.info("Camera access authorized.")
            return true
        case .notDetermined:
            Current.Log.info("Camera access not determined.")
            sessionQueue.suspend()
            let status = await requestAccess()
            sessionQueue.resume()
            return status
        case .denied:
            Current.Log.info("Camera access denied.")
            return false
        case .restricted:
            Current.Log.info("Camera library access restricted.")
            return false
        @unknown default:
            return false
        }
    }

    private func deviceInputFor(device: AVCaptureDevice?) -> AVCaptureDeviceInput? {
        guard let validDevice = device else { return nil }
        do {
            return try AVCaptureDeviceInput(device: validDevice)
        } catch {
            Current.Log.error("Error getting capture device input: \(error.localizedDescription)")
            return nil
        }
    }

    private func updateSessionForCaptureDevice(_ captureDevice: AVCaptureDevice) {
        guard isCaptureSessionConfigured else { return }

        captureSession.beginConfiguration()
        defer { captureSession.commitConfiguration() }

        for input in captureSession.inputs {
            if let deviceInput = input as? AVCaptureDeviceInput {
                captureSession.removeInput(deviceInput)
            }
        }

        if let deviceInput = deviceInputFor(device: captureDevice) {
            if !captureSession.inputs.contains(deviceInput), captureSession.canAddInput(deviceInput) {
                captureSession.addInput(deviceInput)
                configureFocus(for: deviceInput.device)
            }
        }
    }

    private func configureFocus(for device: AVCaptureDevice) {
        do {
            try device.lockForConfiguration()

            if device.isFocusModeSupported(.continuousAutoFocus) {
                device.focusMode = .continuousAutoFocus
            }

            // Set focus point to center
            if device.isFocusPointOfInterestSupported {
                device.focusPointOfInterest = CGPoint(x: 0.5, y: 0.5) // Center of the screen
            }

            device.unlockForConfiguration()
        } catch {
            Current.Log.error("Error setting  barcode scanner camera focus: \(error)")
        }
    }

    func start() async {
        guard !captureSession.isRunning else { return }

        let authorized = await checkAuthorization()
        guard authorized else {
            Current.Log.error("Camera access was not authorized.")
            return
        }

        if isCaptureSessionConfigured {
            if !captureSession.isRunning {
                sessionQueue.async { [self] in
                    captureSession.startRunning()
                }
            }
            return
        }

        sessionQueue.async { [self] in
            configureCaptureSession { success in
                // Only now is the format known that the camera takes its pictures in.
                self.applyScanArea()
                guard success else { return }
                self.captureSession.startRunning()
            }
        }
    }

    func stop() {
        guard isCaptureSessionConfigured else { return }

        if captureSession.isRunning {
            sessionQueue.async {
                self.captureSession.stopRunning()
            }
        }

        previewStream = nil
        addToPreviewStream = nil
    }

    func toggleFlashlight() {
        guard let captureDevice, captureDevice.hasTorch else { return }

        do {
            try captureDevice.lockForConfiguration()

            if captureDevice.torchMode == .off {
                try captureDevice.setTorchModeOn(level: AVCaptureDevice.maxAvailableTorchLevel)
            } else {
                captureDevice.torchMode = .off
            }

            captureDevice.unlockForConfiguration()
        } catch {
            Current.Log.info("Flashlight could not be used: \(error)")
        }
    }

    func turnOffFlashlight() {
        guard let captureDevice, captureDevice.hasTorch else { return }

        do {
            try captureDevice.lockForConfiguration()
            captureDevice.torchMode = .off
            captureDevice.unlockForConfiguration()
        } catch {
            Current.Log.info("Flashlight could not be turned off: \(error)")
        }
    }

    var currentVideoOrientation: AVCaptureVideoOrientation {
        get async {
            await withCheckedContinuation { continuation in
                sessionQueue.async { [self] in
                    continuation.resume(returning: videoOrientation)
                }
            }
        }
    }

    // A Mac is not held at an angle: its cameras are left at the orientation they deliver.
    #if !os(macOS)
    func updateVideoOrientation(for interfaceOrientation: UIInterfaceOrientation) {
        guard let orientation = AVCaptureVideoOrientation(interfaceOrientation: interfaceOrientation) else { return }
        sessionQueue.async { [self] in
            videoOrientation = orientation
            applyVideoOrientation()
        }
    }
    #endif

    var currentVideoRotationAngle: CGFloat {
        get async {
            await withCheckedContinuation { continuation in
                sessionQueue.async { [self] in
                    continuation.resume(returning: rotationAngle)
                }
            }
        }
    }

    func updateVideoRotationAngle(_ angle: CGFloat) {
        sessionQueue.async { [self] in
            guard videoRotationAngle != angle else { return }
            videoRotationAngle = angle
            applyVideoOrientation()
        }
    }

    /// How far the picture is turned, whichever of the two says so.
    private var rotationAngle: CGFloat {
        if let videoRotationAngle {
            return videoRotationAngle
        }
        return switch videoOrientation {
        case .landscapeRight: 0
        case .portraitUpsideDown: 270
        case .landscapeLeft: 180
        default: 90
        }
    }

    private func applyVideoOrientation() {
        let connection = videoOutput?.connection(with: .video)
        if #available(iOS 17, macOS 14, *), let videoRotationAngle {
            connection?.setVideoRotationAngleIfSupported(videoRotationAngle)
        } else {
            connection?.setVideoOrientationIfSupported(videoOrientation)
        }
        applyScanArea()
    }

    private func applyScanArea() {
        // Without a camera there is no picture to look in, and so no part of it.
        let size = captureDevice.map { CMVideoFormatDescriptionGetDimensions($0.activeFormat.formatDescription) }
        let sensorSize = CGSize(width: Int(size?.width ?? 0), height: Int(size?.height ?? 0))
        let rect = sessionScanArea?.rectOfInterest(sensorSize: sensorSize, rotationAngle: rotationAngle)
        metadataOutput.rectOfInterest = rect ?? BarcodeScannerScanArea.wholePicture
    }
}

extension BarcodeScannerCamera: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        guard let pixelBuffer = sampleBuffer.imageBuffer else { return }
        addToPreviewStream?(CIImage(cvPixelBuffer: pixelBuffer))
    }
}

extension BarcodeScannerCamera: AVCaptureMetadataOutputObjectsDelegate {
    func metadataOutput(
        _ output: AVCaptureMetadataOutput,
        didOutput metadataObjects: [AVMetadataObject],
        from connection: AVCaptureConnection
    ) {
        // Avoid several detections if user keeps camera pointing to the same barcode
        if let lastDetection {
            guard Current.date().timeIntervalSince(lastDetection) > 1.5 else { return }
        }

        if let metadataObject = metadataObjects.first {
            let format = metadataObject.type.haString
            guard let readableObject = metadataObject as? AVMetadataMachineReadableCodeObject else { return }
            guard let stringValue = readableObject.stringValue else { return }
            feedbackGenerator.notificationOccurred(.success)
            lastDetection = Current.date()
            delegate?.didDetectBarcode(stringValue, format: format)
        }
    }
}
