import Foundation
@testable import HomeAssistant
import Testing

struct NativeAudioQueueTests {
    private func item(_ id: String, resource: NativeAudioQueueItem.Resource? = nil) -> NativeAudioQueueItem {
        .init(id: id, title: id, artist: nil, album: nil, resource: resource)
    }

    @Test func advancesThroughThousandItemsWithoutResolvingTheirResources() throws {
        let items = (0 ..< 1000).map { item(String($0)) }
        var queue = try NativeAudioQueue(items: items)
        for index in 0 ..< 1000 {
            #expect(queue.currentItem?.id == String(index))
            #expect(queue.currentItem?.resource == nil)
            #expect(queue.advance() == (index < 999))
        }
        #expect(queue.items.count == 1000)
        #expect(queue.currentID == "999")
        let movedBack = queue.previous()
        #expect(movedBack)
        #expect(queue.currentID == "998")
    }

    @Test func rejectedMutationsLeaveTheQueueUnchanged() throws {
        var queue = try NativeAudioQueue(items: [item("a"), item("b")])
        #expect(throws: NativeAudioQueueError.invalidQueue) {
            try queue.append([item("c"), item("a")], expectedRevision: 1)
        }
        #expect(throws: NativeAudioQueueError.invalidQueue) {
            try queue.reorder(ids: ["a", "a"], expectedRevision: 1)
        }
        #expect(throws: NativeAudioQueueError.itemNotFound) {
            try queue.remove(ids: ["b", "missing"], expectedRevision: 1)
        }
        #expect(queue.items.map(\.id) == ["a", "b"])
        #expect(queue.currentID == "a")
        #expect(queue.revision == 1)
    }

    @Test func reorderingPreservesCurrentItemAndRejectsAnOutdatedWriter() throws {
        var queue = try NativeAudioQueue(items: [item("a"), item("b"), item("c")], startID: "b")
        try queue.reorder(ids: ["c", "b", "a"], expectedRevision: 1)
        #expect(queue.currentID == "b")
        #expect(throws: NativeAudioQueueError.staleQueue) {
            try queue.remove(ids: ["b"], expectedRevision: 1)
        }
        let advanced = queue.advance()
        #expect(advanced)
        #expect(queue.currentID == "a")
        #expect(queue.revision == 2)
    }

    @Test func appendingPreservesTheCurrentItemAndMakesTheNewEntryPlayable() throws {
        var queue = try NativeAudioQueue(items: [item("a")])
        try queue.append([item("b")], expectedRevision: 1)
        #expect(queue.currentID == "a")
        #expect(queue.items.map(\.id) == ["a", "b"])
        #expect(queue.revision == 2)
        let advanced = queue.advance()
        #expect(advanced)
        #expect(queue.currentID == "b")
    }

    @Test func removingCurrentItemSelectsItsNextSurvivingSuccessorOrStops() throws {
        var queue = try NativeAudioQueue(items: [item("a"), item("b"), item("c"), item("d")], startID: "b")
        try queue.remove(ids: ["b", "c"], expectedRevision: 1)
        #expect(queue.currentID == "d")
        try queue.remove(ids: ["d"], expectedRevision: 2)
        #expect(queue.currentID == nil)
        #expect(queue.items.map(\.id) == ["a"])
        let advanced = queue.advance()
        #expect(!advanced)
    }

    @Test func resourcesCanBeSuppliedLazilyWithoutChangingQueuePosition() throws {
        var queue = try NativeAudioQueue(items: [item("a"), item("b")])
        let resource = NativeAudioQueueItem.Resource(
            url: URL(string: "https://media.example/audio.mp3?signature=temporary")!,
            mimeType: "audio/mpeg",
            expiresAt: 200
        )
        try queue.updateResource(id: "b", resource: resource, expectedRevision: 1)
        #expect(queue.currentID == "a")
        let advanced = queue.advance()
        #expect(advanced)
        #expect(queue.currentItem?.resource == resource)
        #expect(!resource.isExpired(at: Date(timeIntervalSince1970: 199)))
        #expect(resource.isExpired(at: Date(timeIntervalSince1970: 200)))
    }

    @Test func rejectsInvalidResourcesWithoutReplacingTheExistingOne() throws {
        var queue = try NativeAudioQueue(items: [item("a")])
        for source in ["blob:https://example/id", "file:///tmp/song.mp3", "https://user:password@example/song"] {
            let resource = NativeAudioQueueItem.Resource(
                url: URL(string: source)!, mimeType: "audio/mpeg", expiresAt: nil
            )
            #expect(throws: NativeAudioQueueError.invalidResource) {
                try queue.updateResource(id: "a", resource: resource, expectedRevision: 1)
            }
        }
        #expect(queue.currentItem?.resource == nil)
        #expect(queue.revision == 1)
    }
}
