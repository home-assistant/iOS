import Foundation

/// The bits of an update entity's `supported_features`, the frontend's `UpdateEntityFeature`
/// (`src/data/update.ts`).
public enum UpdateEntityFeature: Int, CaseIterable, Hashable, Sendable {
    case install = 1
    case specificVersion = 2
    case progress = 4
    case backup = 8
    case releaseNotes = 16
}
