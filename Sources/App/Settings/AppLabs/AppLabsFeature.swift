import Foundation
import Shared

enum AppLabsFeature: String, CaseIterable, Identifiable {
    case iosNativeTabBar
    case nativeHome

    /// Kept beside the features' own switches: whether Native UI is offered at all.
    static let nativeHomeVisibilityId = "nativeHomeVisible"

    var id: String { rawValue }

    // App Labs is limited to TestFlight builds while its features mature.
    static var isLabsAvailable: Bool {
        Current.isTestFlight
    }

    var title: String {
        switch self {
        case .iosNativeTabBar: return L10n.Settings.AppLabs.IosNativeTabBar.title
        case .nativeHome: return L10n.Settings.AppLabs.NativeHome.title
        }
    }

    var footer: String {
        switch self {
        case .iosNativeTabBar: return L10n.Settings.AppLabs.IosNativeTabBar.summary
        case .nativeHome: return L10n.Settings.AppLabs.NativeHome.summary
        }
    }

    var isAvailableOnThisDevice: Bool {
        switch self {
        case .iosNativeTabBar:
            if #available(iOS 26, *) {
                return !Current.isCatalyst
            }
            return false
        case .nativeHome:
            // The native home covers the frontend's own sidebar, so the native tab bar is what
            // leads to every other page. It is offered where the tab bar is, and never on a Mac,
            // whichever way the app got there: the Mac has its own sidebar and window chrome.
            return !Current.isCatalyst && !ProcessInfo.processInfo.isiOSAppOnMac
                && AppLabsFeature.iosNativeTabBar.isAvailableOnThisDevice
        }
    }

    /// Whether the feature is offered to the user. Native UI is hidden unless it was made visible.
    func isVisible(in enabledFeatureIds: Set<String>) -> Bool {
        switch self {
        case .iosNativeTabBar: return true
        case .nativeHome: return enabledFeatureIds.contains(Self.nativeHomeVisibilityId)
        }
    }

    var isEnabled: Bool {
        get {
            isEnabled(in: Current.appLabs.enabledFeatureIds)
        }
        nonmutating set {
            Current.appLabs.setEnabled(newValue, featureId: rawValue)
        }
    }

    /// Resolves against an explicit set of enabled ids, for publishers that emit before the store's
    /// property is updated. A feature that is not visible is off, whatever was stored for it.
    func isEnabled(in enabledFeatureIds: Set<String>) -> Bool {
        guard Self.isLabsAvailable, isAvailableOnThisDevice, isVisible(in: enabledFeatureIds) else { return false }
        return enabledFeatureIds.contains(rawValue)
    }

    /// Whether another feature that is switched on brings this one along, so that it is in use
    /// whatever its own switch says. The native home always comes with the native tab bar.
    func isImplied(in enabledFeatureIds: Set<String>) -> Bool {
        switch self {
        case .iosNativeTabBar: return AppLabsFeature.nativeHome.isEnabled(in: enabledFeatureIds)
        case .nativeHome: return false
        }
    }

    /// Whether the native tab bar is in use: switched on itself, or brought along by the native
    /// home.
    static func isNativeTabBarActive(in enabledFeatureIds: Set<String>) -> Bool {
        iosNativeTabBar.isEnabled(in: enabledFeatureIds) || iosNativeTabBar.isImplied(in: enabledFeatureIds)
    }

    static var isNativeTabBarActive: Bool {
        isNativeTabBarActive(in: Current.appLabs.enabledFeatureIds)
    }

    /// Shows Native UI in App Labs, or hides it. Either way it starts switched off.
    static func toggleNativeHomeVisibility() {
        let isVisible = nativeHome.isVisible(in: Current.appLabs.enabledFeatureIds)
        nativeHome.isEnabled = false
        Current.appLabs.setEnabled(!isVisible, featureId: nativeHomeVisibilityId)
    }

    static func availableFeatures(in enabledFeatureIds: Set<String>) -> [AppLabsFeature] {
        allCases.filter { $0.isAvailableOnThisDevice && $0.isVisible(in: enabledFeatureIds) }
    }
}
