import Foundation
import Shared

/// What the warning shown before Native Home is turned on tells the user, one row each, in order.
enum NativeHomeWarningPoint: String, CaseIterable, Identifiable {
    case experiment
    case missingFeatures
    case customCards
    case advancedUsers

    var id: String { rawValue }

    var title: String {
        switch self {
        case .experiment: return L10n.Settings.AppLabs.NativeHome.Warning.Experiment.title
        case .missingFeatures: return L10n.Settings.AppLabs.NativeHome.Warning.MissingFeatures.title
        case .customCards: return L10n.Settings.AppLabs.NativeHome.Warning.CustomCards.title
        case .advancedUsers: return L10n.Settings.AppLabs.NativeHome.Warning.AdvancedUsers.title
        }
    }

    var body: String {
        switch self {
        case .experiment: return L10n.Settings.AppLabs.NativeHome.Warning.Experiment.body
        case .missingFeatures: return L10n.Settings.AppLabs.NativeHome.Warning.MissingFeatures.body
        case .customCards: return L10n.Settings.AppLabs.NativeHome.Warning.CustomCards.body
        case .advancedUsers: return L10n.Settings.AppLabs.NativeHome.Warning.AdvancedUsers.body
        }
    }

    var icon: WhatsNewIcon {
        switch self {
        case .experiment: return .sfSymbol(.testtube2)
        case .missingFeatures: return .sfSymbol(.squareDashed)
        case .customCards: return .sfSymbol(.puzzlepiece)
        case .advancedUsers: return .sfSymbol(.wrenchAndScrewdriver)
        }
    }
}
