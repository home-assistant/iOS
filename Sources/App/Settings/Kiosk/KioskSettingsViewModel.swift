import Combine
import Foundation
import LocalAuthentication
import Shared
import SwiftUI

@MainActor
final class KioskSettingsViewModel: ObservableObject {
    @Published var settings = KioskSettings()
    @Published var servers: [Server] = []
    @Published var panels: [AppPanel] = []
    @Published var showError = false
    @Published var isShowingHideSettingsEntryConfirmation = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var isUnlocked = true

    private var cancellables = Set<AnyCancellable>()
    private var isInitialLoad = true
    private var isApplyingExternalUpdate = false
    private var syncedSettings = KioskSettings()
    private var pendingLocalSaveCount = 0
    private var hasAuthenticatedSession = false
    /// Makes the context that asks for the device owner; tests pass one that answers by itself.
    private let makeAuthenticationContext: () -> LAContext

    init(makeAuthenticationContext: @escaping () -> LAContext = { LAContext() }) {
        self.makeAuthenticationContext = makeAuthenticationContext
        load()
        setupAutoSave()
        observeExternalUpdates()
    }

    private func setupAutoSave() {
        $settings
            .dropFirst() // Skip the value emitted for the current state
            .filter { [weak self] _ in
                guard let self else { return false }
                return !isInitialLoad && !isApplyingExternalUpdate
            }
            .handleEvents(receiveOutput: { [weak self] _ in
                self?.pendingLocalSaveCount += 1
            })
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self else { return }
                pendingLocalSaveCount = max(0, pendingLocalSaveCount - 1)
                guard pendingLocalSaveCount == 0 else { return }
                save()
            }
            .store(in: &cancellables)
    }

    /// Keeps multiple open kiosk settings screens (e.g. macOS Settings window + corner sheet) in sync
    /// so editing in one never overwrites changes saved from the other.
    private func observeExternalUpdates() {
        Current.kiosk.settingsPublisher
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] incoming in
                guard let self else { return }
                // Wait for any queued local edit to merge against the latest DB row rather than
                // clobbering in-flight local changes with a delayed observation.
                guard pendingLocalSaveCount == 0 else { return }
                applyExternalSettings(incoming)
            }
            .store(in: &cancellables)
    }

    private func applyExternalSettings(_ incoming: KioskSettings) {
        var resolved = incoming
        if resolved.serverId == nil {
            resolved.serverId = servers.first?.identifier.rawValue
        }
        let wasRequiringAuthentication = syncedSettings.requireAuthentication
        syncedSettings = resolved
        if !resolved.requireAuthentication {
            isUnlocked = true
        } else if !wasRequiringAuthentication, !hasAuthenticatedSession {
            isUnlocked = false
        }
        guard resolved != settings else { return }
        isApplyingExternalUpdate = true
        let serverChanged = resolved.serverId != settings.serverId
        settings = resolved
        isApplyingExternalUpdate = false
        if serverChanged {
            reloadPanels()
        }
    }

    func load() {
        servers = Current.servers.all
        do {
            if let stored = try KioskSettings.current() {
                settings = stored
            } else {
                settings = KioskSettings()
            }
        } catch {
            Current.Log.error("Failed to load kiosk settings: \(error.localizedDescription)")
        }
        if settings.serverId == nil {
            settings.serverId = servers.first?.identifier.rawValue
        }
        syncedSettings = settings
        isUnlocked = !settings.requireAuthentication
        reloadPanels()
        isInitialLoad = false
    }

    func authenticateIfNeeded() {
        guard settings.requireAuthentication, !isUnlocked else { return }
        authenticate()
    }

    func authenticate() {
        let context = makeAuthenticationContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            Current.Log.error("Kiosk authentication unavailable: \(error?.localizedDescription ?? "unknown")")
            hasAuthenticatedSession = true
            isUnlocked = true
            return
        }
        context.evaluatePolicy(
            .deviceOwnerAuthentication,
            localizedReason: L10n.Kiosk.Authentication.reason
        ) { [weak self] success, error in
            if let error {
                Current.Log.error("Kiosk authentication failed: \(error.localizedDescription)")
            }
            Task { @MainActor in
                if success {
                    self?.hasAuthenticatedSession = true
                }
                self?.isUnlocked = success
            }
        }
    }

    /// The switch reads what is stored but never writes it directly: hiding the entry is the one
    /// setting that can lock a user out of their own kiosk, so turning it on raises the confirmation
    /// below instead, and only accepting that stores it.
    var settingsEntryHidden: Binding<Bool> {
        Binding(
            get: { self.settings.settingsEntryHidden },
            set: { self.settingsEntryHiddenDidChange($0) }
        )
    }

    func settingsEntryHiddenDidChange(_ isHidden: Bool) {
        if isHidden {
            isShowingHideSettingsEntryConfirmation = true
        } else {
            settings.settingsEntryHidden = false
        }
    }

    func confirmHidingSettingsEntry() {
        settings.settingsEntryHidden = true
    }

    func reloadPanels() {
        guard let serverId = settings.serverId else {
            panels = []
            return
        }
        do {
            panels = try AppPanel.panels(serverId: serverId) ?? []
        } catch {
            Current.Log.error("Failed to load kiosk dashboards: \(error.localizedDescription)")
            panels = []
        }
    }

    /// Picker binding for the target server: clears the selected dashboard only when the user picks
    /// a different server locally, leaving external settings sync free to update server and dashboard
    /// together.
    var serverSelection: Binding<String?> {
        Binding(
            get: { self.settings.serverId },
            set: { newValue in
                guard newValue != self.settings.serverId else { return }
                self.settings.serverId = newValue
                self.serverDidChange()
            }
        )
    }

    func serverDidChange() {
        settings.dashboard = nil
        reloadPanels()
    }

    @discardableResult
    func save() -> Bool {
        guard isUnlocked else {
            applyExternalSettings(syncedSettings)
            return false
        }
        let local = settings
        let base = syncedSettings
        let defaultServerId = servers.first?.identifier.rawValue
        let sessionAuthenticated = hasAuthenticatedSession
        do {
            let outcome = try Current.database().write { db -> (settings: KioskSettings, saved: Bool) in
                var stored = try KioskSettings.fetchOne(db) ?? KioskSettings()
                if stored.serverId == nil {
                    stored.serverId = defaultServerId
                }
                if stored.requireAuthentication, !base.requireAuthentication,
                   !local.requireAuthentication, !sessionAuthenticated {
                    // Another window enabled authentication before this unauthenticated edit ran;
                    // reject the write so this window relocks instead of persisting changes.
                    return (stored, false)
                }
                var merged = Self.merge(local: local, onto: stored, base: base)
                if merged.serverId == nil {
                    merged.serverId = local.serverId
                }
                try merged.insert(db, onConflict: .replace)
                return (merged, true)
            }
            if outcome.saved, local.requireAuthentication, !base.requireAuthentication {
                // This window enabled authentication itself; keep its active session unlocked even if
                // an earlier observation arrives before the echoed save.
                hasAuthenticatedSession = true
            }
            applyExternalSettings(outcome.settings)
            return outcome.saved
        } catch {
            Current.Log.error("Failed to save kiosk settings: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
            showError = true
            return false
        }
    }

    private static func merge(
        local: KioskSettings,
        onto stored: KioskSettings,
        base: KioskSettings
    ) -> KioskSettings {
        var merged = stored
        func apply(_ keyPath: WritableKeyPath<KioskSettings, some Equatable>) {
            if local[keyPath: keyPath] != base[keyPath: keyPath] {
                merged[keyPath: keyPath] = local[keyPath: keyPath]
            }
        }

        apply(\.enabled)
        apply(\.requireAuthentication)
        apply(\.acceptRemoteCommands)
        apply(\.showRemoteCommandConfirmations)
        apply(\.serverId)
        apply(\.dashboard)
        apply(\.keepScreenOn)
        apply(\.removeHeaderAndSidebar)
        apply(\.hideStatusBar)
        apply(\.autoReload)
        apply(\.settingsEntryPosition)
        apply(\.settingsEntryHidden)
        apply(\.settingsEntryBackgroundColor)
        apply(\.settingsEntryIconColor)
        apply(\.screensaver.enabled)
        apply(\.screensaver.mode)
        apply(\.screensaver.showDate)
        apply(\.screensaver.showSeconds)
        apply(\.screensaver.timeToStart)
        apply(\.screensaver.dimEnabled)
        apply(\.screensaver.dimLevel)
        apply(\.screensaver.pixelShiftEnabled)
        apply(\.screensaver.clockFontWeight)
        apply(\.screensaver.dateFontWeight)
        apply(\.screensaver.clockFontSize)
        apply(\.screensaver.dateFontSize)
        apply(\.screensaver.wakeOnCameraMotion)

        if local.serverId != base.serverId {
            merged.dashboard = local.dashboard
        } else if merged.serverId != base.serverId {
            // Another view switched servers while this view edited the old server's dashboard; keep
            // the new server's dashboard rather than pairing a stale path with the new server.
            merged.dashboard = stored.dashboard
        }
        return merged
    }
}
