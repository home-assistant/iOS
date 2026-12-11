@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The sheet the restored-registrations screen raises over itself: the login page while signing in to a
/// server, which also scrolls that server into view, and the hand-over to the next server.
@MainActor
struct RestoredRegistrationsViewSheetTests {
    private func servers() -> [Server] {
        [
            Server.fake(identifier: "home", initial: with(ServerInfo.fake()) { $0.remoteName = "Home" }),
            Server.fake(identifier: "cabin", initial: with(ServerInfo.fake()) { $0.remoteName = "Cabin" }),
        ]
    }

    @Test func theNextServerIsAnnouncedInTheSheet() async {
        let servers = servers()
        let viewModel = RestoredRegistrationsViewModel(servers: servers, onFinished: {})
        let driver = await SwiftUIScreenDriver.show(
            RestoredRegistrationsView(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        viewModel.sheet = .nextServer(.init(
            previous: servers[0],
            previousState: .done,
            next: servers[1],
            position: 2,
            count: 2,
            goOn: {}
        ))

        let presented = await driver.waitUntil { driver.presented != nil }
        #expect(presented)
        viewModel.sheet = nil
        let dismissed = await driver.waitUntil { driver.presented == nil }
        #expect(dismissed)
    }

    @Test func signingInShowsTheLoginPageForThatServer() async throws {
        let servers = servers()
        let viewModel = RestoredRegistrationsViewModel(servers: servers, onFinished: {})
        let driver = await SwiftUIScreenDriver.show(
            RestoredRegistrationsView(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }
        // A closed loopback port: the login page never reaches a real instance.
        let authDetails = try OnboardingAuthDetails(baseURL: #require(URL(string: "http://127.0.0.1:9")))

        viewModel.sheet = .login(.init(
            viewModel: OnboardingAuthLoginViewModel(authDetails: authDetails),
            server: servers[1],
            position: 2,
            count: 2
        ))

        let presented = await driver.waitUntil { driver.presented != nil }
        #expect(presented)
        viewModel.sheet = nil
        let dismissed = await driver.waitUntil { driver.presented == nil }
        #expect(dismissed)
    }
}
