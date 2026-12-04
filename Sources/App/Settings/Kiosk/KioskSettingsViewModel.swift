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

    init() {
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
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.save()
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
                var resolved = incoming
                if resolved.serverId == nil {
                    resolved.serverId = servers.first?.identifier.rawValue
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
            .store(in: &cancellables)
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
        isUnlocked = !settings.requireAuthentication
        reloadPanels()
        isInitialLoad = false
    }

    func authenticateIfNeeded() {
        guard settings.requireAuthentication, !isUnlocked else { return }
        authenticate()
    }

    func authenticate() {
        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
            Current.Log.error("Kiosk authentication unavailable: \(error?.localizedDescription ?? "unknown")")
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

    func serverDidChange() {
        settings.dashboard = nil
        reloadPanels()
    }

    @discardableResult
    func save() -> Bool {
        do {
            try Current.database().write { db in
                try settings.insert(db, onConflict: .replace)
            }
            return true
        } catch {
            Current.Log.error("Failed to save kiosk settings: \(error.localizedDescription)")
            errorMessage = error.localizedDescription
            showError = true
            return false
        }
    }
}
