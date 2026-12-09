import Foundation
@testable import Shared
import SwiftUI

/// Records the server each color lookup was made for, and answers every lookup with fixed colors.
final class RecordingFrontendThemeProvider: FrontendThemeProviderProtocol {
    private(set) var colorLookups: [String?] = []

    func variables(for serverId: String?, appearance: FrontendThemeAppearance) -> [String: FrontendThemeVariable] {
        [:]
    }

    func value(of name: String, for serverId: String?, appearance: FrontendThemeAppearance) -> String? {
        nil
    }

    func color(of name: String, for serverId: String?) -> Color? {
        colorLookups.append(serverId)
        return .red
    }

    func color(_ frontendColor: FrontendColors, for serverId: String?) -> Color {
        colorLookups.append(serverId)
        return .blue
    }

    func color(of name: String, fallback: FrontendColors, for serverId: String?) -> Color {
        .clear
    }

    func store(_ variables: [FrontendThemeVariable], for serverId: String, appearance: FrontendThemeAppearance) {}

    func reload() {}
}
