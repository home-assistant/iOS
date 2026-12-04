import Foundation
import Shared

enum LiveActivityPayloadFieldGroup: CaseIterable, Identifiable {
    case basics
    case content
    case timer
    case progress
    case appearance
    case behavior
    case ending

    var id: Self { self }

    var title: String {
        switch self {
        case .basics: L10n.LiveActivity.Reference.Section.basics
        case .content: L10n.LiveActivity.Reference.Section.content
        case .timer: L10n.LiveActivity.Reference.Section.timer
        case .progress: L10n.LiveActivity.Reference.Section.progress
        case .appearance: L10n.LiveActivity.Reference.Section.appearance
        case .behavior: L10n.LiveActivity.Reference.Section.behavior
        case .ending: L10n.LiveActivity.Reference.Section.ending
        }
    }

    var fields: [LiveActivityPayloadField] {
        switch self {
        case .basics: [.tag, .liveUpdate]
        case .content: [.title, .message, .criticalText]
        case .timer: [.chronometer, .when, .whenRelative, .timerStart]
        case .progress: [.progress, .progressMax, .progressBarColor, .progressBarDirection]
        case .appearance: [.notificationIcon, .notificationIconColor, .backgroundColor, .textColor]
        case .behavior: [.url, .silent, .relevanceScore]
        case .ending: [.clearNotification]
        }
    }
}
