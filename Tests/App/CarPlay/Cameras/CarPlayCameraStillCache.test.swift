import Foundation
@testable import HomeAssistant
import SharedTesting
import Testing
import UIKit

@Suite(.sharedState)
@MainActor
struct CarPlayCameraStillCacheTests {
    private let directory = FileManager.default.temporaryDirectory
        .appendingPathComponent("still-cache-\(UUID().uuidString)", isDirectory: true)

    private func camera(_ entityId: String, server: String = "server/1") -> CarPlayCamera {
        CarPlayCamera(serverId: server, entityId: entityId, name: entityId, isAvailable: true)
    }

    private func image(width: CGFloat = 32, height: CGFloat = 18) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    @Test func aStillIsThereForTheNextLaunch() async {
        defer { try? FileManager.default.removeItem(at: directory) }
        let door = camera("camera.door")
        CarPlayCameraStillCache(directory: directory).store(image(), for: door)

        let nextLaunch = CarPlayCameraStillCache(directory: directory)
        let isCached = await LoadTolerantDeadline.waitUntil {
            nextLaunch.stills(for: [door, camera("camera.other")]).keys.sorted() == ["camera.door"]
        }
        #expect(isCached)
        #expect(nextLaunch.stills(for: [camera("camera.door", server: "2")]).isEmpty)
    }

    @Test func stillsOfARemovedServerAreDeleted() async {
        defer { try? FileManager.default.removeItem(at: directory) }
        let cache = CarPlayCameraStillCache(directory: directory)
        let kept = camera("camera.door")
        let removed = camera("camera.door", server: "removed")
        cache.store(image(), for: kept)
        cache.store(image(), for: removed)
        _ = await LoadTolerantDeadline.waitUntil { !cache.stills(for: [removed]).isEmpty }

        // The servers may not be loaded yet, which must not cost the whole cache.
        cache.removeStills(exceptForServers: [])
        cache.removeStills(exceptForServers: ["server/1"])

        let isRemoved = await LoadTolerantDeadline.waitUntil { cache.stills(for: [removed]).isEmpty }
        #expect(isRemoved)
        #expect(cache.stills(for: [kept]).count == 1)
    }

    /// Losing the cache only costs a placeholder.
    @Test func aFolderThatCannotBeWrittenIsNoProblem() async throws {
        defer { try? FileManager.default.removeItem(at: directory) }
        try Data().write(to: directory)
        let cache = CarPlayCameraStillCache(directory: directory)

        cache.store(image(), for: camera("camera.door"))
        cache.removeStills(exceptForServers: ["server/1"])

        #expect(cache.stills(for: [camera("camera.door")]).isEmpty)
    }

    @Test func largeStillsAreScaledDown() async {
        let large = await CarPlayCameraStillCache.scaledDown(image(width: 1920, height: 1080))
        #expect(large.size == CGSize(width: 640, height: 360))
        let small = await CarPlayCameraStillCache.scaledDown(image())
        #expect(small.size == CGSize(width: 32, height: 18))
    }

    @Test func cardsAreWideWithAndWithoutAStill() throws {
        guard #available(iOS 26.4, *) else { return }
        for still in [nil, image(width: 40, height: 40)] {
            let card = CarPlayCameraCardImage.image(from: still)
            #expect(abs(card.size.width / card.size.height - 16 / 9) < 0.02)
            #expect(card.size.width * card.scale <= 641, "no more pixels than the widest still has")
        }
    }
}
