import Foundation
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Covers the client certificate screen reached from a server's settings, with and without a
/// certificate installed.
@Suite(.sharedState)
@MainActor
struct ClientCertificateViewTests {
    private func server(certificate: ClientCertificate?) -> Server {
        let info = ServerInfo(
            name: "Test Server",
            connection: .init(
                externalURL: URL(string: "https://external.example.com"),
                internalURL: URL(string: "http://internal.example.com:8123"),
                cloudhookURL: nil,
                remoteUIURL: nil,
                webhookID: "webhook-id",
                webhookSecret: nil,
                internalSSIDs: ["MyWifi"],
                internalHardwareAddresses: nil,
                isLocalPushEnabled: false,
                securityExceptions: .init(),
                connectionAccessSecurityLevel: .mostSecure,
                clientCertificate: certificate
            ),
            token: .init(accessToken: "token", refreshToken: "refresh", expiration: Date()),
            version: "2024.1"
        )
        return Server.fake(identifier: .init(rawValue: "test-server"), initial: info)
    }

    private let layout: SwiftUISnapshotLayout = .fixed(width: 390, height: 600)

    @Test func notConfigured() async throws {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        Current.servers = FakeServerManager(initial: 0)

        assertLightDarkSnapshots(
            of: NavigationView {
                ClientCertificateView(viewModel: ConnectionSettingsViewModel(server: server(certificate: nil)))
            },
            drawHierarchyInKeyWindow: true,
            layout: layout
        )
    }

    @Test func expired() async throws {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        Current.servers = FakeServerManager(initial: 0)

        let certificate = ClientCertificate(
            keychainIdentifier: "test-server",
            displayName: "home.p12",
            importedAt: Date(timeIntervalSince1970: 1_600_000_000),
            expiresAt: Date(timeIntervalSince1970: 1_650_000_000)
        )
        assertLightDarkSnapshots(
            of: NavigationView {
                ClientCertificateView(viewModel: ConnectionSettingsViewModel(server: server(certificate: certificate)))
            },
            drawHierarchyInKeyWindow: true,
            layout: layout
        )
    }

    @Test func importing() async throws {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        Current.servers = FakeServerManager(initial: 0)

        let viewModel = ConnectionSettingsViewModel(server: server(certificate: nil))
        viewModel.isImportingCertificate = true
        assertLightDarkSnapshots(
            of: NavigationView { ClientCertificateView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true,
            layout: layout
        )
    }

    @Test func configured() async throws {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        Current.servers = FakeServerManager(initial: 0)

        let certificate = ClientCertificate(
            keychainIdentifier: "test-server",
            displayName: "home.p12",
            importedAt: Date(timeIntervalSince1970: 1_700_000_000),
            expiresAt: Date(timeIntervalSince1970: 1_900_000_000)
        )
        assertLightDarkSnapshots(
            of: NavigationView {
                ClientCertificateView(viewModel: ConnectionSettingsViewModel(server: server(certificate: certificate)))
            },
            drawHierarchyInKeyWindow: true,
            layout: layout
        )
    }

    // MARK: - Importing and removing

    /// Picking a certificate file asks for its password: a wrong one reports the failure, the right one
    /// installs the certificate, which Remove takes away again once confirmed.
    @Test func importingAndRemovingACertificate() async throws {
        let previousServers = Current.servers
        let servers = FakeServerManager(initial: 0)
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        let server = servers.add(identifier: .init(rawValue: "certificate-\(UUID().uuidString)"), serverInfo: info)
        Current.servers = servers
        let api = HomeAssistantAPI(server: server)
        api.connection = HAMockConnection()
        Current.setCachedApi(api, for: server.identifier)
        let folder = FileManager.default.temporaryDirectory
            .appendingPathComponent("c2-certificate-view-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent("client.p12")
        try ClientCertificateFixtures.oneP12.write(to: file)
        let viewModel = ConnectionSettingsViewModel(server: server)
        defer {
            if let certificate = server.info.connection.clientCertificate {
                try? ClientCertificateManager.shared.delete(certificate: certificate)
            }
            try? FileManager.default.removeItem(at: folder)
            Current.resetAPICache(for: [server.identifier])
            Current.servers = previousServers
        }

        let driver = await SwiftUIScreenDriver.show(ClientCertificateView(viewModel: viewModel))
        defer { driver.close() }

        for password in ["wrong", ClientCertificateFixtures.password] {
            // The import button is the only row under the header.
            await driver.tapRow(IndexPath(item: 0, section: 1))
            await #expect(driver.waitUntil { driver.presented is UIDocumentPickerViewController })
            let picker = try #require(driver.presented as? UIDocumentPickerViewController)
            picker.delegate?.documentPicker?(picker, didPickDocumentsAt: [file])
            #expect(viewModel.isCertificatePasswordPromptPresented)
            // The prompt was asked for while the picker was still up; once the picker is gone it is
            // raised again, as SwiftUI does when the real picker finishes dismissing first.
            await driver.dismissPresented()
            viewModel.isCertificatePasswordPromptPresented = false
            await driver.settle()
            viewModel.isCertificatePasswordPromptPresented = true
            await #expect(driver.waitUntil { driver.alert?.textFields?.isEmpty == false })
            let field = try #require(driver.alert?.textFields?.first)
            field.text = password
            field.sendActions(for: .editingChanged)
            await driver.settle()
            await driver.tapAlertButton(L10n.Settings.ConnectionSection.ClientCertificate.PasswordPrompt.importButton)
            await #expect(driver.waitUntil { !viewModel.isImportingCertificate })
            if password == "wrong" {
                await #expect(driver.waitUntil { driver.alert != nil })
                #expect(driver.alert?.title == L10n.Settings.ConnectionSection.ClientCertificate.ImportError.title)
                await driver.tapAlertButton(L10n.okLabel)
                #expect(viewModel.clientCertificate == nil)
            }
        }
        await #expect(driver.waitUntil { server.info.connection.clientCertificate != nil })

        let labels = await driver.accessibilityLabels()
        let trash = try #require(labels.first { $0 == "Delete" || $0 == "Trash" })
        try await #require(driver.tapButton(titled: trash))
        await #expect(driver.waitUntil { driver.alert != nil })
        await driver.tapAlertButton(L10n.Settings.ConnectionSection.ClientCertificate.RemoveConfirmation.remove)
        #expect(server.info.connection.clientCertificate == nil)
    }
}
