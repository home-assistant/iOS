import Foundation

/// What a watch sensor report can fail with beyond transport and registration errors.
public enum WatchDeviceReporterError: LocalizedError, Equatable {
    /// Home Assistant took the request but rejected these sensors' values; the text lists them.
    case sensorsRejected(String)
    /// The watch was signed out of the server while its report was on its way.
    case signedOut

    public var errorDescription: String? {
        switch self {
        case let .sensorsRejected(description):
            return "Home Assistant rejected \(description)"
        case .signedOut:
            return "Signed out"
        }
    }
}
