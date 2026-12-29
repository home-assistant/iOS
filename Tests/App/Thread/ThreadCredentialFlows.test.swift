import Foundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The Thread credential screens and the view models behind them, driven with a scripted Thread
/// client and mock WebSocket connections. The management view model reads `Current.matter` and
/// `Current.servers` from PromiseKit callbacks, so the suite swaps the global environment.
@MainActor
@Suite(.sharedState)
struct ThreadCredentialFlowsTests {
    private enum TestError: Error {
        case failed
    }

    private final class ScriptedThreadClient: ThreadClientProtocol {
        var credentials: [ThreadCredential] = []
        var retrieveError: Error?
        var saveError: Error?
        var saved: [String] = []
        var deleted: [String] = []

        func retrieveAllCredentials() async throws -> [ThreadCredential] {
            if let retrieveError { throw retrieveError }
            return credentials
        }

        func saveCredential(macExtendedAddress: String, operationalDataSet: String) async throws {
            if let saveError { throw saveError }
            saved.append(operationalDataSet)
        }

        func saveCredential(
            macExtendedAddress: String,
            operationalDataSet: String,
            completion: @escaping (Error?) -> Void
        ) {
            completion(saveError)
        }

        func deleteCredential(macExtendedAddress: String, completion: @escaping (Error?) -> Void) {
            deleted.append(macExtendedAddress)
            completion(TestError.failed)
        }
    }

    private static func credential(_ name: String) -> ThreadCredential {
        .init(
            networkName: name,
            networkKey: "key-\(name)",
            extendedPANID: "pan-\(name)",
            borderAgentID: "agent-\(name)",
            macExtendedAddress: "mac-\(name)",
            activeOperationalDataSet: "tlv-\(name)",
            pskc: "pskc",
            channel: 15,
            panID: "1234"
        )
    }

    private final class Environment {
        let client = ScriptedThreadClient()
        let servers = FakeServerManager()
        var connections: [HAMockConnection] = []
        private let previousClient = Current.matter.threadClientService
        private let previousServers = Current.servers
        private let previousApis = Current.cachedApis

        init(serverCount: Int = 1) {
            Current.matter.threadClientService = client
            Current.servers = servers
            for _ in 0 ..< serverCount {
                // A loopback address nothing listens on, so nothing these APIs send reaches a real
                // Home Assistant on the network.
                var info = ServerInfo.fake()
                info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
                let server = servers.add(identifier: .init(rawValue: UUID().uuidString), serverInfo: info)
                let api = HomeAssistantAPI(server: server)
                let connection = HAMockConnection()
                api.connection = connection
                Current.cachedApis[server.identifier] = api
                connections.append(connection)
            }
        }

        func restore() {
            Current.matter.threadClientService = previousClient
            Current.servers = previousServers
            Current.cachedApis = previousApis
            // A test that stops early leaves requests unanswered; drop them so nothing keeps the APIs alive.
            for connection in connections {
                connection.pendingRequests.removeAll()
                connection.pendingSubscriptions.removeAll()
            }
        }
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(10)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    /// Waits up to 10 s for `condition` and throws when it never holds, so a caller never goes on to
    /// index a request that was not sent.
    private func requireEventually(
        _ condition: () -> Bool,
        sourceLocation: SourceLocation = #_sourceLocation
    ) async throws {
        let met = await waitUntil(condition)
        try #require(met, sourceLocation: sourceLocation)
    }

    private func render(_ view: some View, settle: () async -> Void = {}) async {
        let controller = UIHostingController(rootView: view)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        controller.view.layoutIfNeeded()
        await settle()
        controller.view.layoutIfNeeded()
        window.isHidden = true
        window.rootViewController = nil
    }

    // MARK: - Management view model

    @Test func loadingListsTheKeychainCredentials() async {
        let environment = Environment()
        defer { environment.restore() }
        environment.client.credentials = [Self.credential("home"), Self.credential("office")]

        let viewModel = ThreadCredentialsManagementViewModel()
        await viewModel.loadCredentials()
        #expect(viewModel.configs.count == 1)
        #expect(viewModel.configs.first?.source == .Apple)
        #expect(viewModel.configs.first?.credentials.map(\.networkName) == ["home", "office"])

        environment.client.retrieveError = TestError.failed
        await viewModel.loadCredentials()
        #expect(viewModel.configs.isEmpty)
    }

    @Test func transferToHomeAssistantReportsWhetherEveryServerAccepted() async throws {
        let environment = Environment(serverCount: 2)
        defer { environment.restore() }
        let viewModel = ThreadCredentialsManagementViewModel()

        var results: [Bool] = []
        viewModel.transfer(Self.credential("home"), to: .HomeAssistant) { results.append($0) }
        try await requireEventually { environment.connections.allSatisfy { $0.pendingRequests.count == 1 } }
        environment.connections[0].pendingRequests[0].completion(.success(.empty))
        environment.connections[1].pendingRequests[0].completion(.success(.empty))
        try await requireEventually { results == [true] }

        viewModel.transfer(Self.credential("home"), to: .HomeAssistant) { results.append($0) }
        try await requireEventually { environment.connections.allSatisfy { $0.pendingRequests.count == 2 } }
        environment.connections[0].pendingRequests[1].completion(.success(.empty))
        environment.connections[1].pendingRequests[1].completion(.failure(.internal(debugDescription: "nope")))
        try await requireEventually { results == [true, false] }

        // Transfers to the Apple keychain aren't implemented and never answer.
        viewModel.transfer(Self.credential("home"), to: .Apple) { results.append($0) }
        #expect(results.count == 2)
    }

    @Test func deletingReloadsTheCredentials() async throws {
        let environment = Environment()
        defer { environment.restore() }
        environment.client.credentials = [Self.credential("home")]
        let viewModel = ThreadCredentialsManagementViewModel()

        viewModel.deleteCredential(nil)
        #expect(environment.client.deleted.isEmpty)

        viewModel.deleteCredential(Self.credential("home"))
        #expect(environment.client.deleted == ["mac-home"])
        try await requireEventually { viewModel.configs.count == 1 }
    }

    // MARK: - Sharing view models

    @Test func keychainSharingSucceedsOrExplainsTheFailure() async {
        let environment = Environment()
        defer { environment.restore() }

        let viewModel = ThreadTransferCredentialToKeychainViewModel(
            macExtendedAddress: "mac",
            activeOperationalDataset: "tlv"
        )
        await viewModel.mainOperation()
        #expect(viewModel.showOperationSuccess)
        #expect(environment.client.saved == ["tlv"])

        environment.client.saveError = ThreadClientServiceError.failedToConvertToHexadecimal
        let hexFailure = ThreadTransferCredentialToKeychainViewModel(
            macExtendedAddress: "m",
            activeOperationalDataset: "x"
        )
        await hexFailure.mainOperation()
        #expect(hexFailure.showAlert)
        if case .error = hexFailure.alertType {} else { Issue.record("expected an error alert") }

        environment.client.saveError = TestError.failed
        let otherFailure = ThreadTransferCredentialToKeychainViewModel(
            macExtendedAddress: "m",
            activeOperationalDataset: "x"
        )
        await otherFailure.mainOperation()
        #expect(otherFailure.showAlert)
        #expect(!otherFailure.showOperationSuccess)
    }

    @Test func homeAssistantSharingImportsEveryCredentialInTurn() async throws {
        let environment = Environment()
        defer { environment.restore() }
        let connection = environment.connections[0]
        let server = environment.servers.all[0]

        environment.client.credentials = []
        let empty = ThreadTransferCredentialToHAViewModel(server: server, threadClient: environment.client)
        await empty.mainOperation()
        #expect(empty.showAlert)
        if case .empty = empty.alertType {} else { Issue.record("expected the empty alert") }

        environment.client.retrieveError = TestError.failed
        let failing = ThreadTransferCredentialToHAViewModel(server: server, threadClient: environment.client)
        await failing.mainOperation()
        if case .error = failing.alertType {} else { Issue.record("expected an error alert") }
        environment.client.retrieveError = nil

        environment.client.credentials = [Self.credential("a"), Self.credential("b")]
        let importing = ThreadTransferCredentialToHAViewModel(server: server, threadClient: environment.client)
        await importing.mainOperation()
        try await requireEventually { connection.pendingRequests.count == 1 }
        connection.pendingRequests[0].completion(.success(.empty))
        try await requireEventually { connection.pendingRequests.count == 2 }
        connection.pendingRequests[1].completion(.success(.empty))
        try await requireEventually { importing.showOperationSuccess }

        let rejected = ThreadTransferCredentialToHAViewModel(server: server, threadClient: environment.client)
        await rejected.mainOperation()
        try await requireEventually { connection.pendingRequests.count == 3 }
        connection.pendingRequests[2].completion(.failure(.internal(debugDescription: "no")))
        try await requireEventually { rejected.showAlert }
        #expect(!rejected.showOperationSuccess)
    }

    // MARK: - Views

    @Test func managementScreenRendersLoadedCredentials() async {
        let environment = Environment()
        defer { environment.restore() }
        environment.client.credentials = [Self.credential("home")]
        await render(NavigationStack { ThreadCredentialsManagementView() })

        let viewModel = ThreadCredentialsManagementViewModel()
        await viewModel.loadCredentials()
        for source in [HAThreadNetworkConfig.Source.Apple, .HomeAssistant] {
            await render(
                ThreadCredentialDetailsView(source: source, credential: Self.credential("home"))
                    .environmentObject(viewModel)
            )
        }
        #expect(viewModel.configs.count == 1)
    }

    @Test func sharingScreenRendersEachOutcome() async {
        let environment = Environment()
        defer { environment.restore() }

        let success = ThreadTransferCredentialToKeychainViewModel(
            macExtendedAddress: "m",
            activeOperationalDataset: "x"
        )
        success.showOperationSuccess = true
        await render(ThreadCredentialsSharingView(viewModel: success))

        environment.client.saveError = TestError.failed
        let failure = ThreadTransferCredentialToKeychainViewModel(
            macExtendedAddress: "m",
            activeOperationalDataset: "x"
        )
        await render(ThreadCredentialsSharingView(viewModel: failure)) {
            _ = await waitUntil { failure.showAlert }
        }
        #expect(failure.showAlert)

        environment.client.credentials = []
        let empty = ThreadTransferCredentialToHAViewModel(
            server: environment.servers.all[0],
            threadClient: environment.client
        )
        await render(ThreadCredentialsSharingView(viewModel: empty)) {
            _ = await waitUntil { empty.showAlert }
        }
        #expect(empty.showAlert)
    }

    // MARK: - Management screen interactions

    /// Every view and accessibility node under `root`, with the elements SwiftUI exposes for its rows.
    private func accessibilityNodes(in root: NSObject) -> [NSObject] {
        var found: [NSObject] = []
        var stack: [NSObject] = [root]
        while let node = stack.popLast() {
            found.append(node)
            if let elements = node.accessibilityElements as? [NSObject] {
                stack.append(contentsOf: elements)
            } else {
                let count = node.accessibilityElementCount()
                if count > 0, count != NSNotFound {
                    for index in 0 ..< count {
                        if let element = node.accessibilityElement(at: index) as? NSObject {
                            stack.append(element)
                        }
                    }
                }
            }
            if let view = node as? UIView {
                stack.append(contentsOf: view.subviews)
            }
        }
        return found
    }

    /// Whether an element on screen is labelled `label`. Accessibility is switched on by
    /// `accessibilityLabels()` when the screen is shown.
    private func shows(_ label: String, in driver: SwiftUIScreenDriver) -> Bool {
        driver.window.layoutIfNeeded()
        return accessibilityNodes(in: driver.window)
            .contains { $0.isAccessibilityElement && $0.accessibilityLabel == label }
    }

    @Test func theManagementScreenListsTheLoadedCredentials() async throws {
        let environment = Environment()
        defer { environment.restore() }
        environment.client.credentials = [Self.credential("home"), Self.credential("office")]
        let driver = await SwiftUIScreenDriver.show(
            ThreadCredentialsManagementView(),
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }
        _ = await driver.accessibilityLabels()

        // Each credential is a collapsed panel in the Apple Keychain section.
        try await requireEventually { shows("Apple Keychain", in: driver) }
        #expect(shows("Expand", in: driver))
    }

    @Test func aCredentialIsDeletedAfterItsRowAsks() async throws {
        let environment = Environment()
        defer { environment.restore() }
        environment.client.credentials = [Self.credential("home"), Self.credential("office")]
        let driver = await SwiftUIScreenDriver.show(
            ThreadCredentialsManagementView(),
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }
        _ = await driver.accessibilityLabels()
        try await requireEventually { shows("Apple Keychain", in: driver) }

        // Answering "No" deletes nothing.
        await #expect(driver.performAccessibilityAction(L10n.delete))
        try await #require(driver.waitUntil { driver.alert != nil })
        // The question points at the credential's row, not at the whole list.
        let anchor = try #require(driver.alertAnchor)
        #expect(anchor.height < 100, "points at \(anchor)")
        await driver.tapAlertButton(L10n.noLabel)
        #expect(environment.client.deleted.isEmpty)

        await #expect(driver.performAccessibilityAction(L10n.delete))
        try await #require(driver.waitUntil { driver.alert != nil })
        await driver.tapAlertButton(L10n.yesLabel)
        try await requireEventually { environment.client.deleted == ["mac-home"] }
    }

    private func showDetails(_ environment: Environment) async -> (SwiftUIScreenDriver, String) {
        let viewModel = ThreadCredentialsManagementViewModel()
        let driver = await SwiftUIScreenDriver.show(
            ThreadCredentialDetailsView(source: .Apple, credential: Self.credential("home"))
                .environmentObject(viewModel),
            size: CGSize(width: 390, height: 844)
        )
        _ = await driver.accessibilityLabels()
        return (driver, L10n.Thread.TransterToHomeassistant.title)
    }

    @Test func aKeychainCredentialIsTransferredToHomeAssistant() async throws {
        let environment = Environment()
        defer { environment.restore() }
        let (driver, transfer) = await showDetails(environment)
        defer { driver.close() }

        await #expect(driver.tapButton(titled: transfer))
        let connection = try #require(environment.connections.first)
        try await requireEventually { !connection.pendingRequests.isEmpty }
        let request = try #require(connection.pendingRequests.first)
        #expect(request.request.type.command == "thread/add_dataset_tlv")
        #expect(request.request.data["tlv"] as? String == "tlv-home")
        request.completion(.success(.empty))

        // The button shows the outcome, then offers the transfer again.
        try await requireEventually { !shows(transfer, in: driver) }
        let deadline = Date().addingTimeInterval(30)
        while !shows(transfer, in: driver), Date() < deadline {
            await driver.settle()
        }
        #expect(shows(transfer, in: driver))
    }

    /// On iOS 27, touch and hold selects only part of a long value, so each value has a button that copies all of it.
    @Test func eachValueCanBeCopied() async {
        let environment = Environment()
        defer { environment.restore() }
        let pasteboard = UIPasteboard.general
        let previous = pasteboard.string
        defer { pasteboard.string = previous ?? "" }
        let (driver, _) = await showDetails(environment)
        defer { driver.close() }

        for (title, value) in [
            (L10n.Thread.BorderAgentId.title, "agent-home"),
            (L10n.Thread.NetworkKey.title, "key-home"),
            (L10n.Thread.ExtendedPanId.title, "pan-home"),
            (L10n.Thread.ActiveOperationalDataSet.title, "tlv-home"),
        ] {
            await #expect(driver.tapButton(titled: "\(L10n.copyLabel) \(title)"))
            #expect(pasteboard.string == value)
        }
    }

    @Test func aRejectedTransferShowsTheFailure() async throws {
        let environment = Environment()
        defer { environment.restore() }
        let (driver, transfer) = await showDetails(environment)
        defer { driver.close() }

        await #expect(driver.tapButton(titled: transfer))
        let connection = try #require(environment.connections.first)
        try await requireEventually { !connection.pendingRequests.isEmpty }
        try #require(connection.pendingRequests.first).completion(.failure(.internal(debugDescription: "rejected")))

        try await requireEventually { !shows(transfer, in: driver) }
        let deadline = Date().addingTimeInterval(30)
        while !shows(transfer, in: driver), Date() < deadline {
            await driver.settle()
        }
        #expect(shows(transfer, in: driver))
    }

    @Test func aFailedShareCanBeRetriedOrClosed() async throws {
        let environment = Environment()
        defer { environment.restore() }
        environment.client.saveError = TestError.failed
        let viewModel = ThreadTransferCredentialToKeychainViewModel(
            macExtendedAddress: "m",
            activeOperationalDataset: "x"
        )
        let driver = await SwiftUIScreenDriver.show(
            ThreadCredentialsSharingView(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        try await requireEventually { driver.alert != nil }
        #expect(driver.alert?.actions.map(\.title) == [L10n.doneLabel, L10n.retryLabel])

        // Retrying runs the share again, which succeeds this time.
        environment.client.saveError = nil
        await driver.tapAlertButton(L10n.retryLabel)
        try await requireEventually { viewModel.showOperationSuccess }
        #expect(environment.client.saved == ["x"])
    }

    @Test func aFailedShareCanBeClosed() async throws {
        let environment = Environment()
        defer { environment.restore() }
        environment.client.saveError = TestError.failed
        let viewModel = ThreadTransferCredentialToKeychainViewModel(
            macExtendedAddress: "m",
            activeOperationalDataset: "x"
        )
        let driver = await SwiftUIScreenDriver.show(
            ThreadCredentialsSharingView(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        try await requireEventually { driver.alert != nil }
        await driver.tapAlertButton(L10n.doneLabel)
        #expect(driver.alert == nil)
        #expect(environment.client.saved.isEmpty)
    }
}
