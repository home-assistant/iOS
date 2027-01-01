import HADashboardUIKit
import SwiftUI

extension SystemLogLevel {
    /// The level as the logs write it: `ui.panel.config.logs.level.*`.
    func title(_ strings: DashboardSystemStrings) -> String {
        switch self {
        case .critical: strings.logsLevelCritical
        case .error: strings.logsLevelError
        case .warning: strings.logsLevelWarning
        case .info: strings.logsLevelInfo
        case .debug: strings.logsLevelDebug
        case .unknown: rawValue.uppercased()
        }
    }

    /// The level's colour (`LEVEL_ICONS`): the error colour for the severe ones, the warning
    /// colour for warnings.
    var color: Color {
        switch self {
        case .critical, .error: .haErrorColor
        case .warning: .haWarningColor
        case .info, .debug, .unknown: Color(uiColor: .secondaryLabel)
        }
    }

    /// The levels the logs page can be narrowed to (`SYSTEM_LOG_LEVELS`): the ones the system
    /// log keeps.
    static var filterable: [SystemLogLevel] {
        [.critical, .error, .warning]
    }
}
