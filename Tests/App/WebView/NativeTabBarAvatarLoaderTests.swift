import HAKit
import HAKit_Mocks
@testable import HomeAssistant
import OHHTTPStubs
import OHHTTPStubsSwift
import PromiseKit
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The bar avatar: the cached picture first, then the one the server has once the user is known.
@Suite(.sharedState)
@MainActor
struct NativeTabBarAvatarLoaderTests {
    private final class Recorder {
        var images: [UIImage] = []
    }

    private struct Context {
        let viewModel: NativeTabBarViewModel
        let api: HomeAssistantAPI
        let connection: HAMockConnection
        let diskCache: FakeDiskCache
        /// Another bar over the same stores, as after a relaunch.
        let makeViewModel: () -> NativeTabBarViewModel
    }

    private func withContext(
        server: Server = .fake(),
        _ body: (Context) async throws -> Void
    ) async throws {
        let previousCachedApis = Current.cachedApis
        let previousDiskCache = Current.diskCache
        defer {
            Current.cachedApis = previousCachedApis
            Current.diskCache = previousDiskCache
        }
        let suiteName = "NativeTabBarAvatarLoaderTests"
        let userDefaults = try #require(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        defer { userDefaults.removePersistentDomain(forName: suiteName) }

        let api = HomeAssistantAPI(server: server)
        let connection = HAMockConnection()
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        let diskCache = FakeDiskCache()
        diskCache.storage[api.profilePictureCacheKey] = try #require(makePicture().pngData())
        Current.diskCache = diskCache

        let makeViewModel = {
            let overlayState = WebFrontendOverlayState()
            return NativeTabBarViewModel(
                sidebar: MacSidebarViewModel(
                    server: server,
                    overlayState: overlayState,
                    snapshotStore: MacSidebarSnapshotStore(userDefaults: userDefaults)
                ),
                overlayState: overlayState,
                tabBarState: NativeTabBarState(),
                extrasStore: NativeTabBarExtrasStore(userDefaults: userDefaults),
                servers: { [server] }
            )
        }
        let viewModel = makeViewModel()
        try await body(Context(
            viewModel: viewModel,
            api: api,
            connection: connection,
            diskCache: diskCache,
            makeViewModel: makeViewModel
        ))
        viewModel.stop()
    }

    @available(iOS 26, *)
    @Test("An active loader shows the cached picture, then fetches the user's own once the user is known")
    func loadsTheCachedPictureThenTheUsersOwn() async throws {
        try await withContext { context in
            let recorder = Recorder()
            let window = show(context.viewModel, isActive: true, recorder: recorder)
            defer { window.isHidden = true }

            let showedThePicture = await waitUntil { recorder.images.last.map(Self.showsThePicture) ?? false }
            #expect(showedThePicture)
            #expect(context.diskCache.storage[context.api.profileNameCacheKey] == nil)

            context.viewModel.start()
            let userRequest = await waitUntil {
                context.connection.pendingRequests.contains { $0.request.type.command == "auth/current_user" }
            }
            #expect(userRequest)
            answerCurrentUser(context.connection)

            let fetchedForTheUser = await waitUntil {
                context.diskCache.storage[context.api.profileNameCacheKey] as? String == "Jane"
            }
            #expect(fetchedForTheUser)
            #expect(recorder.images.last.map(Self.showsThePicture) == true)
        }
    }

    /// A relaunch: the sidebar already has everything the server answers, so nothing about the bar
    /// changes when the user arrives. The picture has to be asked for all the same.
    @available(iOS 26, *)
    @Test("The picture is fetched after a relaunch in which nothing of the sidebar changed")
    func fetchesThePictureWhenTheSidebarIsUnchanged() async throws {
        try await withContext { context in
            // The first launch leaves the sidebar's snapshot.
            context.viewModel.start()
            answerCurrentUser(context.connection)
            await #expect(waitUntil { context.viewModel.profileItem?.title == "Jane" })
            context.viewModel.stop()

            // The second one starts from it, with no picture kept on the device.
            context.diskCache.storage = [:]
            let relaunched = context.makeViewModel()
            #expect(relaunched.profileItem?.title == "Jane")
            let recorder = Recorder()
            let window = show(relaunched, isActive: true, recorder: recorder)
            defer {
                window.isHidden = true
                relaunched.stop()
            }
            await #expect(waitUntil { !recorder.images.isEmpty })
            relaunched.start()
            answerCurrentUser(context.connection)

            await #expect(waitUntil { relaunched.sidebar.user != nil })
            await #expect(waitUntil { statesReads(context.connection) > 0 })
        }
    }

    @available(iOS 26, *)
    @Test("A picture changed or cleared on the server is read again at once")
    func followsThePersonsPicture() async throws {
        try await withContext { context in
            let model = NativeTabBarAvatarModel()
            context.viewModel.start()
            model.follow(context.viewModel.sidebar, isActive: true)
            await #expect(waitUntil { model.picture != nil })
            answerCurrentUser(context.connection)
            await #expect(waitUntil { statesReads(context.connection) == 1 })
            await #expect(waitUntil { personSubscription(context.connection) != nil })
            let subscription = try #require(personSubscription(context.connection))

            // What the picture being loaded is, and then news of something else: nothing to read.
            subscription.handler(subscription.cancellable, Self.person(picture: "/api/image/serve/one/512x512"))
            subscription.handler(subscription.cancellable, Self.person(picture: "/api/image/serve/one/512x512"))
            try await Task.sleep(for: .milliseconds(200))
            #expect(statesReads(context.connection) == 1)

            subscription.handler(subscription.cancellable, Self.person(picture: "/api/image/serve/two/512x512"))
            await #expect(waitUntil { statesReads(context.connection) == 2 })

            subscription.handler(subscription.cancellable, Self.person(picture: nil))
            await #expect(waitUntil { statesReads(context.connection) == 3 })
            let last = try #require(context.connection.pendingRequests.last { Self.readsStates($0.request) })
            last.completion(.success(.array([Self.personState(picture: nil)])))
            await #expect(waitUntil { model.picture == nil })
            #expect(context.diskCache.storage[context.api.profilePictureCacheKey] == nil)

            // With none on the server there is nothing to try again; and once hidden, nothing to follow.
            model.retryIfMissing()
            model.follow(context.viewModel.sidebar, isActive: false)
            model.retryIfMissing()
            try await Task.sleep(for: .milliseconds(200))
            #expect(statesReads(context.connection) == 3)
        }
    }

    @available(iOS 26, *)
    @Test("A server that can narrow what it sends is only asked about the people")
    func followsOnlyThePeopleWhereTheServerCan() async throws {
        let server = Server.fake(update: { $0.version = Version(major: 2026, minor: 12) })
        try await withContext(server: server) { context in
            let model = NativeTabBarAvatarModel()
            context.viewModel.start()
            model.follow(context.viewModel.sidebar, isActive: true)
            answerCurrentUser(context.connection)
            await #expect(waitUntil { personSubscription(context.connection) != nil })

            let subscription = try #require(personSubscription(context.connection))
            let include = subscription.request.data["include"] as? [String: Any]
            #expect(include?["domains"] as? [String] == ["person"])
            model.follow(context.viewModel.sidebar, isActive: false)
        }
    }

    @available(iOS 26, *)
    @Test("The picture beside the server's name is the user's own")
    func theServersAvatarShowsThePicture() async throws {
        try await withContext { context in
            let window = makeWindow()
            window.frame = CGRect(x: 0, y: 0, width: 56, height: 56)
            window.rootViewController = UIHostingController(rootView: ZStack {
                NativeTabBarServerAvatarView(sidebar: context.viewModel.sidebar, title: "Jane", size: 56)
            }.ignoresSafeArea())
            window.isHidden = false
            defer { window.isHidden = true }

            await #expect(waitUntil { Self.showsThePicture(Self.snapshot(of: window)) })
        }
    }

    @available(iOS 26, *)
    @Test("A picture that could not be read is asked for again")
    func retriesAMissingPicture() async throws {
        try await withContext { context in
            context.diskCache.storage = [:]
            let model = NativeTabBarAvatarModel()
            context.viewModel.start()
            model.follow(context.viewModel.sidebar, isActive: true)
            // Nobody to ask for yet.
            model.retryIfMissing()
            #expect(statesReads(context.connection) == 0)
            answerCurrentUser(context.connection)
            await #expect(waitUntil { statesReads(context.connection) == 1 })

            model.retryIfMissing()

            await #expect(waitUntil { statesReads(context.connection) == 2 })
        }
    }

    /// The picture kept from before is shown meanwhile, which does not make the download a success.
    @available(iOS 26, *)
    @Test("A download that failed is tried again, with the picture kept from before on screen", arguments: [
        // Not a server error: the API asks for those again on its own.
        (status: 404, body: Data()),
        (status: 200, body: Data("no picture".utf8)),
    ])
    func retriesAFailedDownloadOverAKeptPicture(status: Int, body: Data) async throws {
        let host = "avatar-download.example.com"
        var downloads = 0
        let descriptor = stub(condition: isHost(host)) { _ in
            downloads += 1
            return HTTPStubsResponse(data: body, statusCode: Int32(status), headers: nil)
        }
        defer { HTTPStubs.removeStub(descriptor) }
        let server = Server.fake(update: {
            $0.connection.set(address: URL(string: "http://\(host):8123"), for: .external)
        })
        try await withContext(server: server) { context in
            let model = NativeTabBarAvatarModel()
            context.viewModel.start()
            model.follow(context.viewModel.sidebar, isActive: true)
            await #expect(waitUntil { model.picture != nil })
            answerCurrentUser(context.connection)
            await #expect(waitUntil { statesReads(context.connection) == 1 })
            let read = try #require(context.connection.pendingRequests.last { Self.readsStates($0.request) })
            read.completion(.success(.array([Self.personState(picture: "/api/image/serve/one/512x512")])))

            // Only once the download failed is there anything to try again.
            let retried = await waitUntil {
                model.retryIfMissing()
                return statesReads(context.connection) > 1
            }

            #expect(retried)
            #expect(downloads == 1)
            #expect(statesReads(context.connection) == 2)
            #expect(model.picture != nil)
        }
    }

    @available(iOS 26, *)
    @Test("An inactive loader keeps the initial and never touches the cache")
    func inactiveLoaderShowsTheInitial() async throws {
        try await withContext { context in
            let recorder = Recorder()
            let window = show(context.viewModel, isActive: false, recorder: recorder)
            defer { window.isHidden = true }

            try? await Task.sleep(for: .milliseconds(300))
            let first = try #require(recorder.images.first)
            #expect(!Self.showsThePicture(first))
            #expect(first.size.width == NativeTabBarAvatarImage.barButtonSize)
            #expect(recorder.images.allSatisfy { !Self.showsThePicture($0) })
        }
    }

    @available(iOS 26, *)
    private func show(_ viewModel: NativeTabBarViewModel, isActive: Bool, recorder: Recorder) -> UIWindow {
        let loader = NativeTabBarAvatarLoader(viewModel: viewModel, isActive: isActive) { avatar in
            Image(uiImage: avatar)
                .onAppear { recorder.images.append(avatar) }
                .onChange(of: avatar) { recorder.images.append(avatar) }
        }
        let window = makeWindow()
        window.frame = CGRect(origin: .zero, size: CGSize(width: 120, height: 120))
        window.rootViewController = UIHostingController(rootView: loader)
        window.isHidden = false
        window.layoutIfNeeded()
        return window
    }

    /// A window of the app's scene: one of no scene is never drawn.
    private func makeWindow() -> UIWindow {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        return scene.map { UIWindow(windowScene: $0) } ?? UIWindow()
    }

    private func answerCurrentUser(_ connection: HAMockConnection) {
        for pending in connection.pendingRequests where pending.request.type.command == "auth/current_user" {
            pending.completion(.success(.dictionary([
                "id": "user", "name": "Jane", "is_owner": true, "is_admin": true,
            ])))
        }
    }

    /// Finding the user's picture starts with reading the server's states.
    private func statesReads(_ connection: HAMockConnection) -> Int {
        connection.pendingRequests.filter { Self.readsStates($0.request) }.count
    }

    private static func readsStates(_ request: HARequest) -> Bool {
        request.type == HATypedRequest<[HAEntity]>.fetchStates().request.type
    }

    private func personSubscription(_ connection: HAMockConnection) -> HAMockConnection.PendingSubscription? {
        connection.pendingSubscriptions.last { $0.request.type.command == "subscribe_entities" }
    }

    /// The user's person as one of the server's states.
    private static func personState(picture: String?) -> HAData {
        var attributes: [String: Any] = ["user_id": "user"]
        attributes["entity_picture"] = picture
        return .dictionary([
            "entity_id": "person.jane",
            "state": "home",
            "attributes": attributes,
            "last_changed": "2026-12-23T00:00:00.000000+00:00",
            "last_updated": "2026-12-23T00:00:00.000000+00:00",
            "context": ["id": "1"],
        ])
    }

    /// The user's person as the subscription to the entities sends it.
    private static func person(picture: String?) -> HAData {
        var attributes: [String: Any] = ["user_id": "user"]
        attributes["entity_picture"] = picture
        return .dictionary(["a": ["person.jane": ["s": "home", "a": attributes, "c": "1", "lc": 1.0]]])
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = ContinuousClock.now.advanced(by: .seconds(5))
        while !condition(), ContinuousClock.now < deadline {
            try? await Task.sleep(for: .milliseconds(20))
        }
        return condition()
    }

    private func makePicture() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 56, height: 56)).image { context in
            UIColor.systemOrange.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 56, height: 56))
        }
    }

    private static func snapshot(of window: UIWindow) -> UIImage {
        UIGraphicsImageRenderer(bounds: window.bounds).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
    }

    /// The picture is orange where the initial's placeholder is the brand blue.
    private static func showsThePicture(_ image: UIImage) -> Bool {
        guard let cgImage = image.cgImage else { return false }
        let width = cgImage.width
        let height = cgImage.height
        var pixel = [UInt8](repeating: 0, count: 4)
        pixel.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: 1,
                height: 1,
                bitsPerComponent: 8,
                bytesPerRow: 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return }
            context.draw(cgImage, in: CGRect(x: -width / 2, y: -height / 2, width: width, height: height))
        }
        return pixel[0] > 200 && pixel[2] < 100
    }

    private final class FakeDiskCache: DiskCache {
        enum FakeDiskCacheError: Error {
            case missing
        }

        var storage = [String: Any]()

        func value<T: Codable>(for key: String) -> Promise<T> {
            if let value = storage[key] as? T {
                return .value(value)
            }
            return Promise(error: FakeDiskCacheError.missing)
        }

        func set(_ value: some Codable, for key: String) -> Promise<Void> {
            storage[key] = value
            return .value(())
        }

        func delete(for key: String) -> Promise<Void> {
            storage[key] = nil
            return .value(())
        }
    }
}
