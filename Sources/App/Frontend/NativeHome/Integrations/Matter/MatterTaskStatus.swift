import Foundation
import HADashboardPanelsKit

/// How far a Matter device dialog that does one thing is: not started, running, and how it ended.
enum MatterTaskStatus {
    case idle
    case started
    case failed
    case finished
}
