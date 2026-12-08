@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// Using the connection error sheet: copying the details, running the connectivity checks against the
/// failing address, and sharing the logs.
///
/// `.sharedState`: copying writes the system pasteboard.
@Suite(.sharedState)
@MainActor
struct ConnectionErrorDetailsViewInteractionTests {
    private func show(_ error: Error) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(
            ConnectionErrorDetailsView(server: nil, error: error, showSettingsEntry: false, expandMoreDetails: true),
            size: CGSize(width: 390, height: 1800),
            inNavigationStack: false
        )
    }

    /// `.invalid` is reserved never to resolve, so the checks stop at the name lookup without any traffic.
    private func unresolvableError() throws -> URLError {
        let url = try #require(URL(string: "http://ha.invalid:8123"))
        return URLError(.cannotFindHost, userInfo: [NSURLErrorFailingURLErrorKey: url])
    }

    @Test func theErrorDetailsCanBeCopied() async throws {
        let previousPasteboard = UIPasteboard.general.string
        defer { UIPasteboard.general.string = previousPasteboard }
        let error = try unresolvableError()
        let driver = await show(error)
        defer { driver.close() }

        let tapped = await driver.tapButton(titled: L10n.Connection.Error.Details.Button.clipboard)

        #expect(tapped)
        let copied = try #require(UIPasteboard.general.string)
        #expect(copied.contains(error.localizedDescription))
        #expect(copied.contains("http://ha.invalid:8123"))
    }

    @Test func theChecksRunAgainstTheFailingAddress() async throws {
        let driver = try await show(unresolvableError())
        defer { driver.close() }

        let tapped = await driver.tapButton(titled: L10n.Connectivity.Diagnostics.start)
        #expect(tapped)

        var labels: [String] = []
        let deadline = Date().addingTimeInterval(30)
        while !labels.contains(L10n.Connectivity.Check.skipped), Date() < deadline {
            labels = await driver.accessibilityLabels()
        }
        #expect(labels.contains(L10n.Connectivity.Check.skipped))
    }

    @Test func theLogsCanBeShared() async throws {
        let driver = try await show(unresolvableError())
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }

        let tapped = await driver.tapButton(titled: Current.Log.exportTitle)
        #expect(tapped)

        let shared = await driver.waitUntil(timeout: 30) { driver.presented is UIActivityViewController }
        #expect(shared)
    }
}
