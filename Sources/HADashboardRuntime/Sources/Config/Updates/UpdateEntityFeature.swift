import Foundation

/// What an update entity can do, as its `supported_features` bits say (`UpdateEntityFeature`).
public enum UpdateEntityFeature: Int, CaseIterable, Sendable {
    case install = 1
    case specificVersion = 2
    case progress = 4
    case backup = 8
    case releaseNotes = 16
}
