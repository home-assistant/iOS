import Foundation
@testable import Shared
import Testing
@testable import TVApp
import UIKit

@MainActor
struct TVTopShelfTests {
    private let folder = TVTopShelfFolder(
        url: FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    )
    private let groups = [
        TVAreaGroup(id: "ground", name: "Ground floor", areas: [
            DashboardArea(areaId: "kitchen", name: "Kitchen", icon: "mdi:stove"),
            DashboardArea(areaId: "living_room", name: "Living room", picture: "/api/image/1"),
        ]),
        TVAreaGroup(id: "", name: nil, areas: [DashboardArea(areaId: "garden", name: "Garden")]),
    ]

    private final class Log {
        var changes = 0
        var pictures: [String] = []
    }

    private func shelf(_ log: Log) -> TVTopShelf {
        TVTopShelf(folder: folder) { log.changes += 1 }
    }

    private var picture: Data {
        UIGraphicsImageRenderer(size: CGSize(width: 20, height: 10)).pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 20, height: 10))
        }
    }

    @Test func theTVsAreaComesFirstAndTheOthersKeepTheirOrder() {
        #expect(TVTopShelf.ordered(groups, first: nil).map(\.areaId) == ["kitchen", "living_room", "garden"])
        #expect(TVTopShelf.ordered(groups, first: "garden").map(\.areaId) == ["garden", "kitchen", "living_room"])
        #expect(TVTopShelf.ordered(groups, first: "attic").map(\.areaId) == ["kitchen", "living_room", "garden"])
    }

    @Test func writesTheAreasWithAnImageEach() async throws {
        let log = Log()
        let shelf = shelf(log)
        let picture = picture
        shelf.show(groups, first: "living_room") { path in
            log.pictures.append(path)
            return picture
        }
        await shelf.finish()
        let contents = try #require(folder.read())
        #expect(contents.items.map(\.title) == ["Living room", "Kitchen", "Garden"])
        #expect(contents.items.map(\.url) == ["living_room", "kitchen", "garden"].map { TVLink.url(areaId: $0) })
        for item in contents.items {
            let image = try #require(UIImage(contentsOfFile: folder.imageURL(item.image).path))
            #expect(image.size.width == TVTopShelfImage.size.width * 2)
            #expect(image.size.height == TVTopShelfImage.size.height * 2)
        }
        #expect(log.pictures == ["/api/image/1"])
        #expect(log.changes == 1)
        folder.remove()
    }

    @Test func writesOnlyWhatChanged() async throws {
        let log = Log()
        let shelf = shelf(log)
        let picture = picture
        let load: TVTopShelf.LoadPicture = { path in
            log.pictures.append(path)
            return picture
        }
        shelf.show(groups, first: nil, loadPicture: load)
        await shelf.finish()
        shelf.show(groups, first: nil, loadPicture: load)
        await shelf.finish()
        #expect(log.changes == 1)

        shelf.show(groups, first: "garden", loadPicture: load)
        await shelf.finish()
        #expect(log.changes == 2)
        #expect(log.pictures.count == 1)

        // An area that is gone takes its image with it.
        shelf.show([groups[1]], first: nil, loadPicture: load)
        await shelf.finish()
        let files = try FileManager.default.contentsOfDirectory(atPath: folder.url.path)
        #expect(files.count == 2)
        folder.remove()
    }

    /// The icon stands in for a picture the server did not give, which is asked for again next time.
    @Test func asksAgainForAPictureThatFailed() async throws {
        let log = Log()
        let shelf = shelf(log)
        shelf.show(groups, first: nil) { _ in nil }
        await shelf.finish()
        let before = try #require(folder.read()?.items[1].image)
        #expect(folder.hasImage(before))
        let picture = picture
        shelf.show(groups, first: nil) { _ in picture }
        await shelf.finish()
        #expect(folder.read()?.items[1].image != before)
        #expect(!folder.hasImage(before))
        #expect(log.changes == 2)
        folder.remove()
    }

    /// tvOS clears the caches when it needs the room.
    @Test func isWrittenAgainWhenItWasCleared() async throws {
        let log = Log()
        let shelf = shelf(log)
        shelf.show([groups[1]], first: nil) { _ in nil }
        await shelf.finish()
        let contents = try #require(folder.read())
        let item = try #require(contents.items.first)
        let image = item.image

        // Writing contents removes the images that are not theirs, which leaves these without one.
        let missing = TVTopShelfContents.Item(id: item.id, title: item.title, image: "missing.jpg", url: item.url)
        try folder.write(TVTopShelfContents(title: contents.title, items: [missing]))
        #expect(!folder.hasImage(image))
        shelf.show([groups[1]], first: nil) { _ in nil }
        await shelf.finish()
        #expect(folder.hasImage(image))

        folder.remove()
        shelf.show([groups[1]], first: nil) { _ in nil }
        await shelf.finish()
        #expect(folder.read()?.items.count == 1)
        #expect(folder.hasImage(image))
        folder.remove()
    }

    @Test func isWrittenAgainWhenItFailed() async throws {
        let shelf = shelf(Log())
        // A file where the folder should be.
        try Data().write(to: folder.url)
        shelf.show([groups[1]], first: nil) { _ in nil }
        await shelf.finish()
        #expect(folder.read() == nil)

        folder.remove()
        shelf.show([groups[1]], first: nil) { _ in nil }
        await shelf.finish()
        #expect(folder.read()?.items.count == 1)
        folder.remove()
    }

    /// Signing out stops the home while it may still be reading the server.
    @Test func aStoppedHomeIsNotShown() async throws {
        let defaults = try #require(UserDefaults(suiteName: "TVTopShelfTests-\(UUID().uuidString)"))
        let servers = ServerManager(defaults: defaults, makeTokenStore: { _ in HAInMemoryTokenStore() })
        let server = servers.add(
            ServerInfo(name: "Demo", urls: [], clientID: "client"),
            token: HATokenInfo(accessToken: "", refreshToken: "", expiration: .distantFuture)
        )
        let shelf = shelf(Log())
        let model = TVHomeModel(server: server, defaults: defaults, topShelf: shelf)
        model.showCurrent()
        model.updateAreas(floors: [], areas: groups.flatMap(\.areas))
        model.chooseArea("garden")
        await shelf.finish()
        #expect(folder.read() == nil)
    }

    @Test func isEmptyOnceSignedOutOrWithoutAreas() async {
        let log = Log()
        let shelf = shelf(log)
        shelf.show([groups[1]], first: nil) { _ in nil }
        await shelf.finish()
        #expect(folder.read() != nil)
        shelf.clear()
        #expect(folder.read() == nil)
        #expect(log.changes == 2)

        shelf.show([groups[1]], first: nil) { _ in nil }
        await shelf.finish()
        shelf.show([], first: nil) { _ in nil }
        await shelf.finish()
        #expect(folder.read() == nil)
    }

    /// App Store Connect turns the whole app down otherwise.
    @Test func theExtensionSaysItNeedsArm64() throws {
        let plugIns = try #require(Bundle.main.builtInPlugInsURL)
        let extensionBundle = try #require(Bundle(url: plugIns.appendingPathComponent("TVTopShelf.appex")))
        let capabilities = extensionBundle.object(forInfoDictionaryKey: "UIRequiredDeviceCapabilities") as? [String]
        #expect(capabilities == ["arm64"])
    }

    @Test func theAppAndItsExtensionShareAFolder() {
        #expect(TVTopShelfFolder.shared?.url.path.hasSuffix("Library/Caches/TopShelf") == true)
    }
}
