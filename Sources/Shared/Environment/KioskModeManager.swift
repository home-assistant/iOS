import Combine
import Foundation
import GRDB

public enum KioskScreensaverCommand: Equatable {
    case show
    case hide
}

/// Holds the live kiosk mode configuration for the running app.
///
/// The configuration is loaded from GRDB on creation and kept up to date through a
/// `ValueObservation`, so any change persisted by the settings UI is reflected here
/// (and in `Current.kioskSettings`) without manual refreshes.
public final class KioskModeManager: ObservableObject {
    @Published public private(set) var settings: KioskSettings
    @Published public private(set) var isCameraOverlayVisible = false
    @Published public private(set) var isScreensaverVisible = false

    public var shouldKeepScreenOn: Bool {
        settings.enabled && settings.keepScreenOn
    }

    /// Emits the current configuration and every subsequent change, for observers outside this module.
    public var settingsPublisher: AnyPublisher<KioskSettings, Never> {
        $settings.eraseToAnyPublisher()
    }

    public var screensaverCommandPublisher: AnyPublisher<KioskScreensaverCommand, Never> {
        screensaverCommandSubject.eraseToAnyPublisher()
    }

    public var cameraOverlayVisiblePublisher: AnyPublisher<Bool, Never> {
        $isCameraOverlayVisible.eraseToAnyPublisher()
    }

    /// Emits camera overlay visibility scoped to a single presenter/window source, so a camera shown in
    /// one Mac window only suppresses the screensaver in that window while `isCameraOverlayVisible` keeps
    /// the aggregate across all windows.
    public func cameraOverlayVisiblePublisher(for source: ObjectIdentifier) -> AnyPublisher<Bool, Never> {
        $visibleCameraOverlaySources
            .map { $0.contains(source) }
            .removeDuplicates()
            .eraseToAnyPublisher()
    }

    /// Emits the current screensaver visibility and every subsequent change, so the kiosk screensaver
    /// sensor can report whether the screensaver is on screen.
    public var screensaverVisiblePublisher: AnyPublisher<Bool, Never> {
        $isScreensaverVisible.eraseToAnyPublisher()
    }

    public func requestScreensaver(_ command: KioskScreensaverCommand) {
        screensaverCommandSubject.send(command)
    }

    /// Emits each screen brightness set on purpose, before it is applied, so the screensaver can keep it
    /// instead of dimming over it.
    public var screenBrightnessCommandPublisher: AnyPublisher<CGFloat, Never> {
        screenBrightnessCommandSubject.eraseToAnyPublisher()
    }

    #if os(iOS)
    /// Sets the screen brightness on purpose, such as for `kiosk_set_brightness`. Call on the main queue.
    public func setScreenBrightness(_ level: CGFloat) {
        screenBrightnessCommandSubject.send(level)
        Current.setScreenBrightness(level)
    }
    #endif

    public func setScreensaverMode(_ mode: KioskScreensaverMode) {
        do {
            try Current.database().write { db in
                var settings = try KioskSettings.fetchOne(db) ?? KioskSettings()
                settings.screensaver.mode = mode
                try settings.insert(db, onConflict: .replace)
            }
        } catch {
            Current.Log.error("Failed to set kiosk screensaver mode: \(error)")
        }
    }

    public func setScreensaverDimLevel(_ level: Double) {
        do {
            try Current.database().write { db in
                var settings = try KioskSettings.fetchOne(db) ?? KioskSettings()
                settings.screensaver.dimLevel = min(max(level, 0), 1)
                try settings.insert(db, onConflict: .replace)
            }
        } catch {
            Current.Log.error("Failed to set kiosk screensaver dim level: \(error)")
        }
    }

    /// Turning this off does not switch the display off: the system gets its idle timer back and
    /// sleeps the display after the device's Auto-Lock interval.
    public func setKeepScreenOn(_ keepScreenOn: Bool) {
        do {
            try Current.database().write { db in
                var settings = try KioskSettings.fetchOne(db) ?? KioskSettings()
                settings.keepScreenOn = keepScreenOn
                try settings.insert(db, onConflict: .replace)
            }
        } catch {
            Current.Log.error("Failed to set kiosk keep screen on: \(error)")
        }
    }

    public func setCameraOverlayVisible(_ visible: Bool) {
        var updated = visibleCameraOverlaySources
        if visible {
            updated.insert(defaultVisibilitySource)
        } else {
            updated.removeAll()
        }
        applyCameraOverlaySources(updated)
    }

    public func setCameraOverlayVisible(_ visible: Bool, source: ObjectIdentifier) {
        var updated = visibleCameraOverlaySources
        if visible {
            updated.insert(source)
        } else {
            updated.remove(source)
            updated.remove(defaultVisibilitySource)
        }
        applyCameraOverlaySources(updated)
    }

    private func applyCameraOverlaySources(_ updated: Set<ObjectIdentifier>) {
        guard updated != visibleCameraOverlaySources else { return }
        visibleCameraOverlaySources = updated
        let nextVisible = !updated.isEmpty
        if isCameraOverlayVisible != nextVisible {
            isCameraOverlayVisible = nextVisible
        }
    }

    /// Called by the screensaver controller whenever the screensaver is shown or dismissed.
    public func setScreensaverVisible(_ visible: Bool) {
        if visible {
            visibleScreensaverSources.insert(defaultVisibilitySource)
        } else {
            visibleScreensaverSources.removeAll()
        }
        let nextVisible = !visibleScreensaverSources.isEmpty
        if isScreensaverVisible != nextVisible {
            isScreensaverVisible = nextVisible
        }
    }

    public func setScreensaverVisible(_ visible: Bool, source: ObjectIdentifier) {
        if visible {
            visibleScreensaverSources.insert(source)
        } else {
            visibleScreensaverSources.remove(source)
            visibleScreensaverSources.remove(defaultVisibilitySource)
        }
        let nextVisible = !visibleScreensaverSources.isEmpty
        if isScreensaverVisible != nextVisible {
            isScreensaverVisible = nextVisible
        }
    }

    private let screensaverCommandSubject = PassthroughSubject<KioskScreensaverCommand, Never>()
    private let screenBrightnessCommandSubject = PassthroughSubject<CGFloat, Never>()
    private var observation: AnyDatabaseCancellable?
    /// The kiosk `enabled` flag the sensor sync last saw, used to detect actual transitions.
    private var lastSyncedKioskEnabled: Bool
    @Published private var visibleCameraOverlaySources = Set<ObjectIdentifier>()
    private var visibleScreensaverSources = Set<ObjectIdentifier>()
    private var defaultVisibilitySource: ObjectIdentifier { ObjectIdentifier(self) }

    public init() {
        let settings = (try? KioskSettings.current()) ?? KioskSettings()
        self.settings = settings
        self.lastSyncedKioskEnabled = settings.enabled
        observe()
    }

    private func observe() {
        let observation = ValueObservation.tracking { db in try KioskSettings.fetchOne(db) }
        self.observation = observation.start(
            in: Current.database(),
            onError: { error in
                Current.Log.error("Kiosk settings observation failed: \(error)")
            },
            onChange: { [weak self] settings in
                // ValueObservation notifies on the main queue by default.
                let settings = settings ?? KioskSettings()
                Current.Log.info("Kiosk settings changed, enabled: \(settings.enabled)")
                self?.settings = settings
                self?.syncKioskSensorsEnabled(with: settings)
            }
        )
    }

    /// Turns the kiosk brightness, volume and screensaver sensors on or off alongside kiosk mode,
    /// but only when kiosk mode actually transitions. The observation also fires with its initial
    /// value on every manager creation (each app launch, and once per process that touches
    /// `Current.kiosk`); syncing on those deliveries would silently revert a user's explicit choice
    /// in Settings → Sensors, which is how sensors kept deactivating without user input (#5261,
    /// #5306).
    private func syncKioskSensorsEnabled(with settings: KioskSettings) {
        guard settings.enabled != lastSyncedKioskEnabled else { return }
        lastSyncedKioskEnabled = settings.enabled

        // On macOS, keep kiosk sensors under explicit per-server Settings -> Sensors controls so
        // toggling kiosk mode does not silently turn sensors on or off for other servers.
        guard !Current.isCatalyst else { return }

        let servers = Current.servers.all
        for sensorId in [WebhookSensorId.kioskBrightness, .kioskVolume, .kioskScreensaver] {
            // Every server is checked rather than any one of them: a selection that differs between
            // servers already satisfies "any", and skipping on that would leave behind the servers
            // that disagree.
            guard servers.contains(where: {
                Current.sensors.isEnabled(uniqueID: sensorId.rawValue, for: $0) != settings.enabled
            }) else { continue }
            // Kiosk mode is a property of the device rather than of one server, so its own sensors
            // follow it everywhere the device reports.
            Current.sensors.setEnabledForAllServers(settings.enabled, forUniqueID: sensorId.rawValue)
        }
    }
}
