@testable import HADashboardUIKit
import HAKit
import Testing
import UIKit

// swiftformat:disable hoistAwait hoistTry

/// Where the picture behind a page is fetched from: the server for its own, the host it names for
/// any other, which gets nothing of the server's.
@MainActor
struct DashboardPagePicturesTests {
    /// What was asked for, and of whom.
    private final class Requests {
        var server: [DashboardImageSource] = []
        var remote: [String] = []
    }

    private static let picture: Data = {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2), format: format).pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        }
    }()

    private static func context(answering data: Data? = picture) -> (DashboardContext, Requests) {
        let context = DashboardContext()
        let requests = Requests()
        context.loadImageData = { source in
            requests.server.append(source)
            return data
        }
        context.loadRemoteImageData = { url in
            requests.remote.append(url.absoluteString)
            return data
        }
        return (context, requests)
    }

    @Test(arguments: ["/local/wall.jpg", "local/wall.jpg"])
    func aPathIsTheServers(address: String) async {
        let (context, requests) = Self.context()

        #expect(await context.pictureData(at: address) != nil)
        #expect(requests.server == [.serverPath("/local/wall.jpg")])
        #expect(requests.remote.isEmpty)
    }

    @Test(arguments: [
        ("https://cdn.example.com/a.jpg", "https://cdn.example.com/a.jpg"),
        ("//cdn.example.com/a.jpg", "https://cdn.example.com/a.jpg"),
    ])
    func anotherHostsIsNotAskedOfTheServer(address: String, asked: String) async {
        let (context, requests) = Self.context()

        #expect(await context.pictureData(at: address) != nil)
        #expect(requests.remote == [asked])
        #expect(requests.server.isEmpty)
    }

    @Test(arguments: ["file:///etc/hosts", "javascript:alert(1)", "data:image/png;base64,AAAA"])
    func anythingElseIsNotFetched(address: String) async {
        let (context, requests) = Self.context()

        #expect(await context.pictureData(at: address) == nil)
        #expect(requests.remote.isEmpty)
        #expect(requests.server.isEmpty)
    }

    @Test func mediaIsFetchedFromWhereTheServerSaysItIs() async {
        let (context, requests) = Self.context()
        context.resolveMediaAddress = { $0 == "media-source://image_upload/1" ? "/api/image/serve/1/original" : nil }

        #expect(await context.pictureData(at: "media-source://image_upload/1") != nil)
        #expect(await context.pictureData(at: "media-source://image_upload/2") == nil)
        #expect(requests.server == [.serverPath("/api/image/serve/1/original")])
    }

    @Test func aPictureIsFetchedOnce() async {
        let (context, requests) = Self.context()
        let pictures = DashboardPagePictures.pictures(for: context)

        #expect(await pictures.load("/a.png", context: context)?.size == CGSize(width: 4, height: 2))
        #expect(await pictures.load("/a.png", context: context) != nil)
        #expect(pictures.picture(at: "/a.png") != nil)
        #expect(requests.server.count == 1)
        #expect(DashboardPagePictures.pictures(for: DashboardContext()).picture(at: "/a.png") == nil)
    }

    @Test func whatIsNoPictureIsNotKept() async {
        let (context, _) = Self.context(answering: Data("<html>".utf8))
        let pictures = DashboardPagePictures()

        #expect(await pictures.load("/a.png", context: context) == nil)
        #expect(pictures.picture(at: "/a.png") == nil)
    }

    // MARK: - Image entities

    private static let imageEntity = "media-source://image/image.doorbell"

    private static func show(_ state: String, token: String, in context: DashboardContext) throws {
        let entity = try HAEntity(
            entityId: "image.doorbell",
            state: state,
            lastChanged: .distantPast,
            lastUpdated: .distantPast,
            attributes: ["entity_picture": "/api/image_proxy/image.doorbell?token=\(token)"],
            context: .init(id: "", userId: nil, parentId: nil)
        )
        context.states.update(HACachedStates(entitiesDictionary: [entity.entityId: entity]))
    }

    /// The frontend asks again when the entity's state or its picture's address is another.
    @Test(arguments: [("09:30", "1"), ("08:00", "2")])
    func anImageEntitysIsFetchedAgainWhenItHasAnother(state: String, token: String) async throws {
        let (context, requests) = Self.context()
        let pictures = DashboardPagePictures()
        try Self.show("08:00", token: "1", in: context)

        _ = await pictures.load(Self.imageEntity, context: context)
        _ = await pictures.load(Self.imageEntity, context: context)
        #expect(requests.server == [.serverPath("/api/image_proxy/image.doorbell?token=1")])

        try Self.show(state, token: token, in: context)
        _ = await pictures.load(Self.imageEntity, context: context)
        #expect(requests.server.count == 2)
        #expect(requests.server.last == .serverPath("/api/image_proxy/image.doorbell?token=\(token)"))
    }

    @Test func theOneBeforeStaysWhileTheLatestCannotBeHad() async throws {
        let (context, _) = Self.context()
        let pictures = DashboardPagePictures()
        try Self.show("08:00", token: "1", in: context)
        let first = await pictures.load(Self.imageEntity, context: context)
        try #require(first != nil)

        try Self.show("09:30", token: "2", in: context)
        context.loadImageData = { _ in nil }
        let second = await pictures.load(Self.imageEntity, context: context)

        #expect(second?.image === first?.image)
        #expect(pictures.picture(at: Self.imageEntity)?.image === first?.image)
    }

    /// An answer that comes after the entity has moved on does not replace the newer picture.
    @Test func aLateAnswerDoesNotReplaceANewerPicture() async throws {
        let (context, _) = Self.context()
        let pictures = DashboardPagePictures()
        try Self.show("08:00", token: "1", in: context)
        _ = await pictures.load(Self.imageEntity, context: context)
        var newer: DashboardPagePicture?
        try Self.show("08:30", token: "2", in: context)
        context.loadImageData = { [weak context] _ in
            guard let context else {
                return nil
            }
            // While this one is on its way the entity gets another, which is there first.
            context.loadImageData = { _ in Self.picture }
            try? Self.show("09:00", token: "3", in: context)
            newer = await pictures.load(Self.imageEntity, context: context)
            return Self.picture
        }

        let late = await pictures.load(Self.imageEntity, context: context)

        try #require(newer != nil)
        #expect(late?.image === newer?.image)
        #expect(pictures.picture(at: Self.imageEntity)?.image === newer?.image)
    }

    @Test func whoeverDrawsThemIsToldOfEachChange() throws {
        let (context, _) = Self.context()
        try Self.show("08:00", token: "1", in: context)
        var told: [[String: String]] = []
        let following = DashboardPagePictures
            .versions(of: ["/local/a.png", Self.imageEntity], context: context)
            .sink { told.append($0) }
        defer { following.cancel() }

        try Self.show("08:00", token: "1", in: context)
        try Self.show("09:30", token: "1", in: context)

        #expect(told.count == 2)
        #expect(told.allSatisfy { Array($0.keys) == [Self.imageEntity] })
        #expect(told.first != told.last)
    }

    /// A page without image entities is told once that there are none.
    @Test func otherPicturesHaveNoVersion() {
        let (context, _) = Self.context()
        var told: [[String: String]] = []
        let following = DashboardPagePictures.versions(of: ["/local/a.png"], context: context).sink { told.append($0) }
        defer { following.cancel() }

        #expect(told == [[:]])
        #expect(DashboardPagePictures.version(of: "/local/a.png", context: context) == nil)
    }
}
