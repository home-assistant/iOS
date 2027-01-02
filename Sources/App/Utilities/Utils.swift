import Foundation
import GRDB
import KeychainAccess
#if os(iOS)
import SafariServices
#endif
import Security
import Shared

private enum DeleteKeychainError: LocalizedError {
    case keychain(OSStatus)

    var errorDescription: String? {
        switch self {
        case let .keychain(status):
            "Keychain error: \(status)"
        }
    }
}

func resetStores() {
    do {
        try keychain.removeAll()
    } catch {
        Current.Log.error("Error when trying to delete everything from Keychain!")
    }

    // Wiping the app-group domain would also wipe the deleted-server tombstones, and
    // without them a late writer holding a Server reference — e.g. the local-push
    // extension refreshing a token in its own process — re-creates the entry in the
    // shared Keychain and the "deleted" servers come back on next launch.
    let deletedServerTombstones = prefs.array(forKey: ServerManagerImpl.deletedServersPrefsKey)

    let bundleId = Bundle.main.bundleIdentifier!
    UserDefaults.standard.removePersistentDomain(forName: bundleId)
    UserDefaults.standard.removePersistentDomain(forName: AppConstants.AppGroupID)
    prefs.removePersistentDomain(forName: AppConstants.AppGroupID)

    if let deletedServerTombstones {
        prefs.set(deletedServerTombstones, forKey: ServerManagerImpl.deletedServersPrefsKey)
    }

    do {
        try Current.database().eraseAllData()
    } catch {
        Current.Log.error("Error when trying to delete everything from the app database: \(error)")
    }

    Current.notificationHistoryStore.clearAllEntries()
    removeResetCaches()

    Current.clientEventStore.addEvent(ClientEvent(
        text: L10n.Settings.Debugging.ResetApp.clientEvent,
        type: .settings
    ))
}

/// Nothing reads the pre-GRDB Realm store anymore; a reset shouldn't leave it on disk.
func removeResetCaches(paths: ManageStoragePaths = .live) {
    let caches = paths.widgetCache + paths.watchItemCache + paths.legacyRealmStore
    for url in caches {
        removeAppCache(at: url)
    }
}

private func removeAppCache(at url: URL) {
    guard FileManager.default.fileExists(atPath: url.path) else { return }

    do {
        try FileManager.default.removeItem(at: url)
    } catch {
        Current.Log.error("Error when trying to delete app cache at \(url.path): \(error)")
    }
}

func deleteKeychainCompletely() throws {
    let keychainClasses: [CFString] = [
        kSecClassGenericPassword,
        kSecClassInternetPassword,
        kSecClassCertificate,
        kSecClassKey,
        kSecClassIdentity,
    ]

    for keychainClass in keychainClasses {
        let status = SecItemDelete([kSecClass as String: keychainClass] as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw DeleteKeychainError.keychain(status)
        }
    }

    UserDefaults(suiteName: AppConstants.AppGroupID)?.removeObject(forKey: "deviceUID")
    // Do not mark servers as deleted here. We want the sanitized GRDB mirror to
    // survive the forced restart so startup can recover the server list.
}

func openURLInBrowser(_ urlToOpen: URL, _ sender: PlatformViewController?) {
    guard ["http", "https"].contains(urlToOpen.scheme?.lowercased()) else {
        URLOpener.shared.open(urlToOpen, options: [:], completionHandler: nil)
        return
    }

    let browserPreference = prefs.string(forKey: "openInBrowser")
        .flatMap { OpenInBrowser(rawValue: $0) } ?? .Safari
    let privateTabPreference = prefs.bool(forKey: "openInPrivateTab")

    switch browserPreference {
    case .Chrome where OpenInChromeController.sharedInstance.isChromeInstalled():
        OpenInChromeController.sharedInstance.openInChrome(urlToOpen, callbackURL: nil)
    case .Firefox where OpenInFirefoxControllerSwift().isFirefoxInstalled():
        OpenInFirefoxControllerSwift().openInFirefox(urlToOpen, privateTab: privateTabPreference)
    case .FirefoxFocus where OpenInFirefoxControllerSwift(type: .focus).isFirefoxInstalled():
        OpenInFirefoxControllerSwift(type: .focus).openInFirefox(urlToOpen)
    case .FirefoxKlar where OpenInFirefoxControllerSwift(type: .klar).isFirefoxInstalled():
        OpenInFirefoxControllerSwift(type: .klar).openInFirefox(urlToOpen)
    #if os(iOS)
    case .SafariInApp where sender != nil:
        let sfv = SFSafariViewController(url: urlToOpen)
        sender!.present(sfv, animated: true)
    #endif
    default:
        URLOpener.shared.open(urlToOpen, options: [:], completionHandler: nil)
    }
}

func convertToDictionary(text: String) -> [String: Any]? {
    if let data = text.data(using: .utf8) {
        do {
            return try JSONSerialization.jsonObject(with: data) as? [String: Any]
        } catch {
            Current.Log.error("Error converting JSON string to dict: \(error)")
        }
    }
    return nil
}

func setDefaults() {
    if prefs.object(forKey: "lastInstalledShortVersion") == nil, prefs.object(forKey: "periodicUpdateInterval") == nil {
        prefs.set(SettingsStore.newInstallPeriodicUpdateInterval, forKey: "periodicUpdateInterval")
    }

    prefs.set(AppConstants.build, forKey: "lastInstalledBundleVersion")
    prefs.set(AppConstants.version, forKey: "lastInstalledShortVersion")

    if prefs.object(forKey: "openInBrowser") == nil {
        if prefs.bool(forKey: "openInChrome") {
            prefs.set(OpenInBrowser.Chrome.rawValue, forKey: "openInBrowser")
            prefs.removeObject(forKey: "openInChrome")
        } else {
            prefs.set(OpenInBrowser.Safari.rawValue, forKey: "openInBrowser")
        }
    }

    if prefs.object(forKey: "confirmBeforeOpeningUrl") == nil {
        prefs.setValue(true, forKey: "confirmBeforeOpeningUrl")
    }
}
