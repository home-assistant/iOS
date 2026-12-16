import GRDB
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The camera player driven from the outside: which player it mounts for the stream types the
/// server reports, falling back when WebRTC can't be set up, and listing the other cameras in the name's menu. The
/// server only has a loopback address and a mock WebSocket.
///
/// `.sharedState`: the tests swap `Current.servers`, `Current.database` and the cached APIs.
@Suite(.sharedState)
@MainActor
struct CameraPlayerViewInteractionTests {
    private struct World {
        let server: Server
        let connection: HAMockConnection
        let listener: CountingHTTPListener
    }

    private func withWorld(cameras: [String: String], _ body: (World) async throws -> Void) async throws {
        let previousServers = Current.servers
        let previousDatabase = Current.database
        let previousCachedApis = Current.cachedApis
        defer {
            Current.servers = previousServers
            Current.database = previousDatabase
            Current.cachedApis = previousCachedApis
        }

        // Streams fetched over HTTP (the MJPEG proxy) land on this listener, which refuses them.
        let listener = try CountingHTTPListener()
        defer { listener.stop() }
        let portValue = await listener.waitForPort()
        let port = try #require(portValue)
        let servers = FakeServerManager()
        let server = Server.fake { info in
            info.connection.internalSSIDs = nil
            info.connection.set(address: URL(string: "http://127.0.0.1:\(port)"), for: .external)
        }
        servers.all.append(server)
        Current.servers = servers
        let connection = HAMockConnection()
        connection.setState(.ready(version: "1.0-mock"), waitForQueue: false)
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)

        let database = try DatabaseQueue(path: ":memory:")
        for table in DatabaseQueue.tables() {
            try table.createIfNeeded(database: database)
        }
        try await database.write { db in
            for (entityId, name) in cameras {
                try HAAppEntity(
                    id: ServerEntity.uniqueId(serverId: server.identifier.rawValue, entityId: entityId),
                    entityId: entityId,
                    serverId: server.identifier.rawValue,
                    domain: Domain.camera.rawValue,
                    name: name,
                    icon: nil,
                    rawDeviceClass: nil
                ).insert(db)
            }
        }
        Current.database = { database }

        defer {
            connection.pendingRequests.removeAll()
            connection.pendingSubscriptions.removeAll()
        }
        try await body(World(server: server, connection: connection, listener: listener))
    }

    private func show(_ world: World) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(
            CameraPlayerView(server: world.server, cameraEntityId: "camera.front_door"),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
    }

    private func request(
        _ command: String,
        on world: World,
        driver: SwiftUIScreenDriver
    ) async -> HAMockConnection.PendingRequest? {
        var found: HAMockConnection.PendingRequest?
        _ = await driver.waitUntil(timeout: 30) {
            found = world.connection.pendingRequests.first { $0.request.type.command == command }
            return found != nil
        }
        if found != nil {
            world.connection.pendingRequests.removeAll { $0.request.type.command == command }
        }
        return found
    }

    /// Whether the MJPEG player asked the server for the camera's stream.
    private func requestedMJPEGStream(_ world: World) -> Bool {
        world.listener.requestLines.contains { $0.contains("/api/camera_proxy_stream/camera.front_door") }
    }

    @Test func aCameraWithoutWebRTCOrHLSPlaysMJPEG() async throws {
        try await withWorld(cameras: ["camera.front_door": "Front Door"]) { world in
            let driver = await show(world)
            defer { driver.close() }

            let capabilitiesRequest = await request("camera/capabilities", on: world, driver: driver)
            let capabilities = try #require(capabilitiesRequest)
            capabilities.completion(.success(.init(value: ["frontend_stream_types": [String]()])))

            await #expect(driver.waitUntil(timeout: 30) { requestedMJPEGStream(world) })
            // The listener refuses the stream, and the player says why in place of the picture.
            let deadline = Date().addingTimeInterval(30)
            var explained = false
            while !explained, Date() < deadline {
                explained = await driver.accessibilityLabels().contains { $0.contains("500") }
            }
            #expect(explained)
        }
    }

    @Test func webRTCThatCannotBeSetUpFallsBackToMJPEG() async throws {
        try await withWorld(cameras: ["camera.front_door": "Front Door"]) { world in
            let driver = await show(world)
            defer { driver.close() }

            let capabilitiesRequest = await request("camera/capabilities", on: world, driver: driver)
            let capabilities = try #require(capabilitiesRequest)
            capabilities.completion(.success(.init(value: ["frontend_stream_types": ["web_rtc"]])))

            let clientConfigRequest = await request("camera/webrtc/get_client_config", on: world, driver: driver)
            let clientConfig = try #require(clientConfigRequest)
            clientConfig.completion(.failure(.external(.init(
                code: "home_assistant_error",
                message: "Camera does not support WebRTC"
            ))))

            await #expect(driver.waitUntil(timeout: 30) { requestedMJPEGStream(world) })
        }
    }

    @Test func theNameOpensAMenuOfTheOtherCameras() async throws {
        try await withWorld(cameras: ["camera.front_door": "Front Door", "camera.garden": "Garden"]) { world in
            let driver = await show(world)
            defer {
                driver.host.dismiss(animated: false)
                driver.close()
            }

            let labels = await driver.accessibilityLabels()
            let badge = try #require(labels.first { $0.contains("Front Door") })
            await #expect(driver.tapButton(titled: badge))

            let menuLabels = await driver.accessibilityLabels()
            #expect(menuLabels.contains { $0.contains("Garden") })
        }
    }

    @Test func theCloseButtonDismissesThePlayer() async throws {
        try await withWorld(cameras: ["camera.front_door": "Front Door"]) { world in
            let driver = await SwiftUIScreenDriver.show(Color.clear, size: CGSize(width: 390, height: 844))
            defer {
                driver.host.dismiss(animated: false)
                driver.close()
            }
            driver.host.present(
                UIHostingController(rootView: CameraPlayerView(
                    server: world.server,
                    cameraEntityId: "camera.front_door"
                )),
                animated: false
            )
            await #expect(driver.waitUntil { driver.presented != nil })

            await #expect(driver.tapButton(titled: L10n.closeLabel))

            await #expect(driver.waitUntil { driver.presented == nil })
        }
    }
}
