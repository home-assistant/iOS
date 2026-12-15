import Combine
import Shared
import SwiftUI
import UIKit

struct KioskScreensaverView: View {
    let settings: KioskScreensaverSettings
    let onWake: () -> Void

    var body: some View {
        ZStack {
            Color.black
                .opacity(settings.mode == .dim ? (1 - clampedDimLevel) : 1)

            PixelShiftContainer(enabled: settings.pixelShiftEnabled && settings.mode == .clock) {
                content
            }

            if Current.isCatalyst {
                MacInputWakeOverlay(onWake: onWake)
            }
        }
        // The whole screensaver is edge to edge so the clock centers on the display, not on the
        // safe area a camera or vertical bar (iPhone Duo) leaves.
        .ignoresSafeArea()
        .contentShape(Rectangle())
        .onTapGesture(perform: onWake)
    }

    @ViewBuilder
    private var content: some View {
        if settings.mode == .clock {
            clockView
        }
    }

    private var clampedDimLevel: Double {
        min(max(settings.dimLevel, 0), 1)
    }

    @ViewBuilder
    private var clockView: some View {
        if settings.showSeconds {
            TimelineView(.periodic(from: Date(), by: 1)) { context in
                clockContent(for: context.date)
            }
        } else {
            TimelineView(.everyMinute) { context in
                clockContent(for: context.date)
            }
        }
    }

    private func clockContent(for date: Date) -> some View {
        VStack(spacing: clockPointSize * 0.1) {
            Text(Self.timeText(for: date, showSeconds: settings.showSeconds))
                .font(.system(
                    size: clockPointSize,
                    weight: Self.fontWeight(for: settings.clockFontWeight),
                    design: .rounded
                ))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            if settings.showDate {
                Text(date.formatted(date: .complete, time: .omitted))
                    .font(.system(
                        size: datePointSize,
                        weight: Self.fontWeight(for: settings.dateFontWeight),
                        design: .rounded
                    ))
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
            }
        }
        .foregroundStyle(.white)
        .padding(DesignSystem.Spaces.three)
    }

    private var clockPointSize: CGFloat {
        let clamped = min(max(settings.clockFontSize, 0), 1)
        return 40 + (200 - 40) * CGFloat(clamped)
    }

    private var datePointSize: CGFloat {
        let clamped = min(max(settings.dateFontSize, 0), 1)
        let ratio = 0.1 + (0.34 - 0.1) * clamped
        return clockPointSize * CGFloat(ratio)
    }

    static func timeText(
        for date: Date,
        showSeconds: Bool,
        locale: Locale = .autoupdatingCurrent,
        timeZone: TimeZone = .autoupdatingCurrent
    ) -> String {
        let is24Hour = [.zeroToTwentyThree, .oneToTwentyFour].contains(locale.hourCycle)
        var style = Date.FormatStyle(locale: locale, timeZone: timeZone)
            .hour(is24Hour ? .twoDigits(amPM: .abbreviated) : .defaultDigits(amPM: .abbreviated))
            .minute(.twoDigits)
        if showSeconds {
            style = style.second(.twoDigits)
        }
        return date.formatted(style)
    }

    static func fontWeight(for value: Double) -> Font.Weight {
        let weights: [Font.Weight] = [
            .ultraLight, .thin, .light, .regular, .medium, .semibold, .bold, .heavy, .black,
        ]
        let clamped = min(max(value, 0), 1)
        let index = Int((clamped * Double(weights.count - 1)).rounded())
        return weights[min(max(index, 0), weights.count - 1)]
    }

    private struct MacInputWakeOverlay: UIViewRepresentable {
        let onWake: () -> Void

        func makeUIView(context: Context) -> UIView {
            let view = MacInputWakeView()
            view.onWake = onWake
            return view
        }

        func updateUIView(_ uiView: UIView, context: Context) {
            (uiView as? MacInputWakeView)?.onWake = onWake
        }

        private final class MacInputWakeView: UIView {
            private static let wakeDistanceThreshold: CGFloat = 12
            var onWake: (() -> Void)?
            private var initialHoverPoint: CGPoint?

            override var canBecomeFirstResponder: Bool { true }

            override init(frame: CGRect) {
                super.init(frame: frame)
                backgroundColor = .clear
                let hover = UIHoverGestureRecognizer(target: self, action: #selector(handleHover(_:)))
                addGestureRecognizer(hover)
            }

            @available(*, unavailable)
            required init?(coder: NSCoder) {
                fatalError("init(coder:) has not been implemented")
            }

            override func didMoveToWindow() {
                super.didMoveToWindow()
                guard window != nil else { return }
                DispatchQueue.main.async { [weak self] in
                    guard let self, window != nil else { return }
                    becomeFirstResponder()
                }
            }

            override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
                onWake?()
            }

            @objc private func handleHover(_ recognizer: UIHoverGestureRecognizer) {
                let point = recognizer.location(in: self)
                switch recognizer.state {
                case .began:
                    initialHoverPoint = point
                case .changed:
                    guard let anchor = initialHoverPoint else {
                        initialHoverPoint = point
                        return
                    }
                    if hypot(point.x - anchor.x, point.y - anchor.y) >= Self.wakeDistanceThreshold {
                        initialHoverPoint = point
                        onWake?()
                    }
                default:
                    initialHoverPoint = nil
                }
            }
        }
    }
}

// MARK: - Pixel shift

private enum PixelShift {
    static let interval: TimeInterval = 60

    static func offset(for date: Date) -> CGSize {
        let step = Int(date.timeIntervalSinceReferenceDate / interval)
        let index = ((step % positions.count) + positions.count) % positions.count
        return positions[index]
    }

    private static let positions: [CGSize] = {
        let distance: CGFloat = 12
        return [
            CGSize(width: 0, height: -distance),
            CGSize(width: distance, height: -distance),
            CGSize(width: distance, height: 0),
            CGSize(width: distance, height: distance),
            CGSize(width: 0, height: distance),
            CGSize(width: -distance, height: distance),
            CGSize(width: -distance, height: 0),
            CGSize(width: -distance, height: -distance),
        ]
    }()
}

private struct PixelShiftContainer<Content: View>: View {
    let enabled: Bool
    @ViewBuilder var content: () -> Content

    var body: some View {
        if enabled {
            TimelineView(.periodic(from: Date(), by: PixelShift.interval)) { context in
                let shift = PixelShift.offset(for: context.date)
                content()
                    .offset(x: shift.width, y: shift.height)
                    .animation(.easeInOut(duration: 2), value: shift)
            }
        } else {
            content()
        }
    }
}

// MARK: - Idle controller

/// Drives the screensaver: starts an inactivity timer (per `timeToStart`) and toggles `isActive`. Activity
/// reported via `recordActivity()` resets the timer; `wake()` dismisses an active screensaver.
final class KioskScreensaverController: ObservableObject {
    @Published private(set) var isActive = false {
        didSet {
            guard oldValue != isActive else { return }
            // Mirror visibility into the shared kiosk manager so the kiosk screensaver sensor can report it.
            kiosk.setScreensaverVisible(isActive, source: ObjectIdentifier(self))
        }
    }

    @Published private(set) var screensaver = KioskScreensaverSettings()

    var isIdleTimerArmed: Bool {
        idleTimer != nil
    }

    private let kiosk: KioskModeManager
    private let observeAggregateCameraOverlayWhenUnscoped: Bool
    private var cameraOverlaySource: ObjectIdentifier?
    private var cameraOverlayCancellable: AnyCancellable?
    private var isEnabled = false
    private var isCameraOverlayVisible = false
    private var brightnessBeforeDimming: CGFloat?
    private var idleTimer: Timer?
    /// Runs while the screen is dimmed, to catch a dim request iOS did not carry out.
    private var dimCheckTimer: Timer?
    private let dimCheckInterval: TimeInterval
    private var cancellables = Set<AnyCancellable>()
    private var isMotionObserving = false
    private var isMotionDetected = false

    /// How far the screen may be from the dim level before it is dimmed again.
    private static let dimLevelTolerance: CGFloat = 0.01

    init(
        kiosk: KioskModeManager = Current.kiosk,
        dimCheckInterval: TimeInterval = 5,
        cameraOverlaySource: ObjectIdentifier? = nil,
        observeAggregateCameraOverlayWhenUnscoped: Bool = true
    ) {
        self.kiosk = kiosk
        self.dimCheckInterval = dimCheckInterval
        self.observeAggregateCameraOverlayWhenUnscoped = observeAggregateCameraOverlayWhenUnscoped

        kiosk.settingsPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] in self?.apply($0) }
            .store(in: &cancellables)

        NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)
            .sink { [weak self] _ in
                self?.restartIdleTimer()
                self?.updateBrightness()
            }
            .store(in: &cancellables)
        NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)
            .sink { [weak self] _ in
                self?.idleTimer?.invalidate()
                self?.restoreBrightness()
            }
            .store(in: &cancellables)
        // iOS does not always apply a brightness an app asks for, and can put the screen back on its own;
        // either would leave the screensaver black at full brightness.
        NotificationCenter.default.publisher(for: UIScreen.brightnessDidChangeNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in self?.dimAgainIfScreenDidNotFollow() }
            .store(in: &cancellables)
        // Synchronous, so that it is handled before the brightness changes.
        kiosk.screenBrightnessCommandPublisher
            .sink { [weak self] level in self?.keepBrightnessSetOnPurpose(level) }
            .store(in: &cancellables)

        setCameraOverlaySource(cameraOverlaySource)

        kiosk.screensaverCommandPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] command in
                switch command {
                case .show: self?.show()
                case .hide: self?.wake()
                }
            }
            .store(in: &cancellables)
    }

    /// Scopes camera overlay observation to a single window's presenter on multi-window platforms, or
    /// falls back to the aggregate publisher when `source` is `nil` and aggregate observation is enabled.
    func setCameraOverlaySource(_ source: ObjectIdentifier?) {
        if cameraOverlayCancellable != nil, cameraOverlaySource == source {
            return
        }
        cameraOverlaySource = source
        cameraOverlayCancellable?.cancel()
        cameraOverlayCancellable = nil

        let publisher: AnyPublisher<Bool, Never>?
        if let source {
            publisher = kiosk.cameraOverlayVisiblePublisher(for: source)
        } else if observeAggregateCameraOverlayWhenUnscoped {
            publisher = kiosk.cameraOverlayVisiblePublisher
        } else {
            publisher = nil
        }

        cameraOverlayCancellable = publisher?
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] visible in
                self?.cameraOverlayVisibilityChanged(visible)
            }
    }

    deinit {
        idleTimer?.invalidate()
        restoreBrightness()
        Current.motionDetection.unregister(observer: self)
        // The screensaver is no longer on screen once this controller goes away (e.g. kiosk mode disabled).
        kiosk.setScreensaverVisible(false, source: ObjectIdentifier(self))
    }

    func recordActivity() {
        guard !isActive else { return }
        restartIdleTimer()
    }

    func show() {
        guard isEnabled else { return }
        guard !isCameraOverlayVisible else {
            Current.Log.info("Kiosk: ignoring screensaver show request while a camera is on display")
            return
        }
        idleTimer?.invalidate()
        idleTimer = nil
        isActive = true
        updateBrightness()
    }

    func wake() {
        isActive = false
        updateBrightness()
        restartIdleTimer()
    }

    private func cameraOverlayVisibilityChanged(_ visible: Bool) {
        isCameraOverlayVisible = visible
        if visible {
            idleTimer?.invalidate()
            idleTimer = nil
            if isActive {
                Current.Log.info("Kiosk: camera on display, hiding screensaver")
                isActive = false
            }
        } else {
            restartIdleTimer()
        }
        updateBrightness()
    }

    private func apply(_ settings: KioskSettings) {
        screensaver = settings.screensaver
        isEnabled = settings.enabled && settings.screensaver.enabled
        if !isEnabled {
            isActive = false
        }
        updateMotionObservation()
        restartIdleTimer()
        updateBrightness()
    }

    /// While enabled with "Wake on camera motion", the controller observes the motion
    /// detector for the whole kiosk session (registering keeps the camera capture
    /// session running) so motion counts as activity, like touches: it prevents the
    /// screensaver from starting, and dismisses it when it is on screen.
    private func updateMotionObservation() {
        let shouldObserve = isEnabled
            && screensaver.wakeOnCameraMotion
            && Current.motionDetection.canDetectMotion
        guard shouldObserve != isMotionObserving else { return }
        isMotionObserving = shouldObserve
        if shouldObserve {
            isMotionDetected = Current.motionDetection.isMotionDetected
            Current.motionDetection.register(observer: self)
        } else {
            Current.motionDetection.unregister(observer: self)
            isMotionDetected = false
        }
    }

    private func restartIdleTimer() {
        idleTimer?.invalidate()
        idleTimer = nil
        // Never arm the idle timer while motion is ongoing: it restarts (with the full
        // interval) once the motion detector reports clear.
        guard isEnabled, !isActive, !isMotionDetected, !isCameraOverlayVisible,
              let interval = screensaver.timeToStart.timeInterval else { return }
        idleTimer = Timer.scheduledTimer(
            withTimeInterval: interval,
            repeats: false
        ) { [weak self] _ in
            guard let self, isEnabled else { return }
            isActive = true
            updateBrightness()
        }
    }

    private func updateBrightness() {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        guard shouldDimBrightness else {
            restoreBrightness()
            return
        }

        if brightnessBeforeDimming == nil {
            brightnessBeforeDimming = Current.screenBrightness()
        }

        Current.setScreenBrightness(dimLevel)
        startDimCheck()
        #endif
    }

    #if os(iOS) && !targetEnvironment(macCatalyst)
    private var dimLevel: CGFloat {
        CGFloat(min(max(screensaver.dimLevel, 0), 1))
    }

    private func startDimCheck() {
        guard dimCheckTimer == nil else { return }
        dimCheckTimer = Timer.scheduledTimer(withTimeInterval: dimCheckInterval, repeats: true) { [weak self] _ in
            self?.dimAgainIfScreenDidNotFollow()
        }
    }

    private func stopDimCheck() {
        dimCheckTimer?.invalidate()
        dimCheckTimer = nil
    }
    #endif

    /// While the screensaver has the screen dimmed, dims it again if it is back at the brightness it had
    /// before dimming: iOS either never applied the dim level or put the screen back. Any other brightness
    /// was set on purpose and is left alone; one set with `KioskModeManager.setScreenBrightness(_:)` ends
    /// the check. A change the user makes in Control Center makes the app inactive, which restores the
    /// brightness and ends dimming first.
    private func dimAgainIfScreenDidNotFollow() {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        guard dimCheckTimer != nil, let brightnessBeforeDimming, shouldDimBrightness else { return }
        let current = Current.screenBrightness()
        guard abs(current - dimLevel) > Self.dimLevelTolerance,
              abs(current - brightnessBeforeDimming) <= Self.dimLevelTolerance else { return }
        Current.Log.info("Kiosk: screen brightness is back at \(current), not the dim level \(dimLevel), dimming again")
        Current.setScreenBrightness(dimLevel)
        #endif
    }

    /// A brightness set on purpose while the screen is dimmed, such as with `kiosk_set_brightness`, is kept,
    /// also when it is the brightness from before dimming: it is what dismissing the screensaver restores,
    /// and the screen is not dimmed again until the screensaver next dims it.
    private func keepBrightnessSetOnPurpose(_ level: CGFloat) {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        guard brightnessBeforeDimming != nil else { return }
        brightnessBeforeDimming = level
        stopDimCheck()
        #endif
    }

    private var shouldDimBrightness: Bool {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        UIApplication.shared.applicationState == .active &&
            isEnabled &&
            isActive &&
            screensaver.dimEnabled &&
            !isCameraOverlayVisible
        #else
        false
        #endif
    }

    private func restoreBrightness() {
        #if os(iOS) && !targetEnvironment(macCatalyst)
        stopDimCheck()
        guard let brightnessBeforeDimming else { return }
        Current.setScreenBrightness(brightnessBeforeDimming)
        self.brightnessBeforeDimming = nil
        #endif
    }
}

// MARK: - MotionDetectionObserver

extension KioskScreensaverController: MotionDetectionObserver {
    /// Motion is treated as activity, like touches: while motion is ongoing the idle
    /// timer is held (and an active screensaver is dismissed); when motion clears, the
    /// idle timer restarts with the full interval.
    func motionStateDidChange(for manager: MotionDetectionManager) {
        isMotionDetected = manager.isMotionDetected
        if isMotionDetected {
            if isActive {
                Current.Log.info("Kiosk: motion detected, hiding screensaver")
                wake()
            } else {
                idleTimer?.invalidate()
                idleTimer = nil
            }
        } else {
            restartIdleTimer()
        }
    }
}

struct KioskActivityDetector: UIViewRepresentable {
    let onActivity: () -> Void

    func makeUIView(context: Context) -> UIView {
        let view = ActivityDetectingView()
        view.onActivity = onActivity
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        (uiView as? ActivityDetectingView)?.onActivity = onActivity
    }
}

private final class ActivityDetectingView: UIView, UIGestureRecognizerDelegate {
    private static let hoverActivityThreshold: CGFloat = 4
    var onActivity: (() -> Void)?
    private weak var hoverRecognizer: UIHoverGestureRecognizer?
    private weak var scrollRecognizer: UIPanGestureRecognizer?
    private weak var recognizer: AnyTouchRecognizer?
    private var lastHoverPoint: CGPoint?
    #if targetEnvironment(macCatalyst)
    private nonisolated(unsafe) var keyDownMonitor: AnyObject?
    #endif

    deinit {
        #if targetEnvironment(macCatalyst)
        if let keyDownMonitor {
            Current.macBridge.removeEventMonitor(keyDownMonitor)
        }
        #endif
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()

        if let hoverRecognizer {
            hoverRecognizer.view?.removeGestureRecognizer(hoverRecognizer)
            self.hoverRecognizer = nil
            lastHoverPoint = nil
        }
        if let scrollRecognizer {
            scrollRecognizer.view?.removeGestureRecognizer(scrollRecognizer)
            self.scrollRecognizer = nil
        }
        if let recognizer {
            recognizer.view?.removeGestureRecognizer(recognizer)
            self.recognizer = nil
        }
        #if targetEnvironment(macCatalyst)
        if let keyDownMonitor {
            Current.macBridge.removeEventMonitor(keyDownMonitor)
            self.keyDownMonitor = nil
        }
        #endif

        guard let window else { return }
        if Current.isCatalyst {
            let hover = UIHoverGestureRecognizer(target: self, action: #selector(handleHover(_:)))
            hover.cancelsTouchesInView = false
            hover.delegate = self
            window.addGestureRecognizer(hover)
            hoverRecognizer = hover

            let scroll = UIPanGestureRecognizer(target: self, action: #selector(handleScroll(_:)))
            scroll.allowedScrollTypesMask = .all
            scroll.allowedTouchTypes = []
            scroll.cancelsTouchesInView = false
            scroll.delaysTouchesBegan = false
            scroll.delaysTouchesEnded = false
            scroll.delegate = self
            window.addGestureRecognizer(scroll)
            scrollRecognizer = scroll

            #if targetEnvironment(macCatalyst)
            keyDownMonitor = Current.macBridge.addLocalKeyDownMonitor { [weak self] in
                guard let self, self.window?.isKeyWindow == true else { return }
                onActivity?()
            }
            #endif
        }
        let recognizer = AnyTouchRecognizer()
        recognizer.onTouch = { [weak self] in self?.onActivity?() }
        recognizer.cancelsTouchesInView = false
        recognizer.delaysTouchesBegan = false
        recognizer.delaysTouchesEnded = false
        recognizer.delegate = self
        window.addGestureRecognizer(recognizer)
        self.recognizer = recognizer
    }

    @objc private func handleScroll(_ recognizer: UIPanGestureRecognizer) {
        if recognizer.state == .began || recognizer.state == .changed {
            onActivity?()
        }
    }

    @objc private func handleHover(_ recognizer: UIHoverGestureRecognizer) {
        guard let window else { return }
        let point = recognizer.location(in: window)
        switch recognizer.state {
        case .began:
            lastHoverPoint = point
        case .changed:
            guard let previous = lastHoverPoint else {
                lastHoverPoint = point
                return
            }
            if hypot(point.x - previous.x, point.y - previous.y) >= Self.hoverActivityThreshold {
                lastHoverPoint = point
                onActivity?()
            }
        default:
            lastHoverPoint = nil
        }
    }

    func gestureRecognizer(
        _ gestureRecognizer: UIGestureRecognizer,
        shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer
    ) -> Bool {
        true
    }
}

private final class AnyTouchRecognizer: UIGestureRecognizer {
    var onTouch: (() -> Void)?

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesBegan(touches, with: event)
        onTouch?()
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent) {
        super.touchesMoved(touches, with: event)
        onTouch?()
    }
}
