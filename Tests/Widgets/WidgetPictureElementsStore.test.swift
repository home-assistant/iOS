import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// `.isolatedEnvironment`: only the date is replaced, and the connection and downloads are the
/// test's own.
@Suite(.isolatedEnvironment)
struct WidgetPictureElementsStoreTests {
    private let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    private let card = WidgetPictureElementsCardReference(
        serverId: "server",
        dashboardPath: "lovelace",
        picture: "/local/plan.png"
    )

    private static let picture: Data = {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: .init(width: 2, height: 1), format: format).pngData { context in
            context.fill(CGRect(x: 0, y: 0, width: 2, height: 1))
        }
    }()

    private static func dashboard(_ cards: [[String: Any]]) -> Result<HAData, HAError> {
        .success(.dictionary(["views": [["cards": cards.map { $0.merging(["type": "picture-elements"]) { $1 } }]]]))
    }

    private static func picture(of lookup: WidgetPictureElementsCardLookup) -> String? {
        if case let .found(layout) = lookup {
            return layout.imagePath
        }
        return nil
    }

    @Test func theDefaultDashboardIsAskedForByNull() async throws {
        let connection = WidgetStubConnection(respond: { _ in .success(.dictionary([
            "views": [["cards": [["type": "picture-elements", "image": "/local/plan.png"]]]],
        ])) })
        let store = WidgetPictureElementsStore(directory: directory, connection: { _ in connection })
        let layout = await store.layout(server: .fake(), card: card)
        #expect(Self.picture(of: layout) == "/local/plan.png")
        #expect(connection.sentCommands == ["lovelace/config"])
        #expect(connection.sent.first?.data["url_path"] is NSNull)

        // The next reload, right after a tap, does not ask again.
        _ = await store.layout(server: .fake(), card: card)
        #expect(connection.sent.count == 1)
    }

    @Test func aFailedRequestFallsBackToTheLastCopy() async throws {
        let date = Date()
        Current.date = { date }
        var answer: Result<HAData, HAError> = .success(.dictionary([
            "views": [["cards": [["type": "picture-elements", "image": "/local/plan.png"]]]],
        ]))
        let connection = WidgetStubConnection(respond: { _ in answer })
        let store = WidgetPictureElementsStore(directory: directory, connection: { _ in connection })
        _ = await store.layout(server: .fake(), card: card)

        answer = .failure(.internal(debugDescription: "offline"))
        Current.date = { date.addingTimeInterval(24 * 60 * 60) }
        let layout = await store.layout(server: .fake(), card: card)
        #expect(connection.sent.count == 2)
        #expect(Self.picture(of: layout) == "/local/plan.png")

        // An answer that is not a dashboard, and a server that cannot be reached at all, are failures too.
        answer = .success(.empty)
        await #expect(Self.picture(of: store.layout(server: .fake(), card: card)) == "/local/plan.png")
        let unreachable = WidgetPictureElementsStore(directory: directory, connection: { _ in nil })
        await #expect(Self.picture(of: unreachable.layout(server: .fake(), card: card)) == "/local/plan.png")
        var never = card
        never.picture = "/local/never.png"
        await #expect(unreachable.layout(server: .fake(), card: never) == .unavailable)
    }

    /// A card is found by its picture, wherever it has moved to in the dashboard.
    @Test func aCardIsFoundAfterTheDashboardWasReordered() async throws {
        let date = Date()
        Current.date = { date }
        var answer = Self.dashboard([["image": "/local/plan.png"], ["image": "/local/other.png"]])
        let connection = WidgetStubConnection(respond: { _ in answer })
        let store = WidgetPictureElementsStore(directory: directory, connection: { _ in connection })
        _ = await store.layout(server: .fake(), card: card)

        answer = Self.dashboard([
            ["image": "/local/new.png"],
            ["image": "/local/other.png"],
            ["image": "/local/plan.png?v=2"],
        ])
        Current.date = { date.addingTimeInterval(16 * 60) }
        let layout = await store.layout(server: .fake(), card: card)
        #expect(connection.sent.count == 2)
        #expect(Self.picture(of: layout) == "/local/plan.png?v=2")
    }

    /// The card that took the place of the one that was picked is not shown instead of it, and
    /// neither is the copy from before, once the server has said the card is gone.
    @Test func aCardThatIsNoLongerInTheDashboardIsGone() async throws {
        let date = Date()
        Current.date = { date }
        var answer = Self.dashboard([["image": "/local/plan.png"]])
        let connection = WidgetStubConnection(respond: { _ in answer })
        let store = WidgetPictureElementsStore(directory: directory, connection: { _ in connection })
        _ = await store.layout(server: .fake(), card: card)

        answer = Self.dashboard([["image": "/local/other.png"]])
        Current.date = { date.addingTimeInterval(16 * 60) }
        await #expect(store.layout(server: .fake(), card: card) == .gone)

        answer = .failure(.internal(debugDescription: "offline"))
        await #expect(store.layout(server: .fake(), card: card) == .unavailable)

        // Put back, it is shown again without the widget being edited.
        answer = Self.dashboard([["image": "/local/other.png"], ["image": "/local/plan.png"]])
        await #expect(Self.picture(of: store.layout(server: .fake(), card: card)) == "/local/plan.png")
    }

    @Test func aPictureIsDownloadedOnce() async {
        var downloads = 0
        let store = WidgetPictureElementsStore(directory: directory, download: { _, _ in
            downloads += 1
            return Self.picture
        })
        let server = Server.fake()
        await #expect(store.picture(server: server, path: "/local/plan.png") == Self.picture)
        await #expect(store.picture(server: server, path: "/local/plan.png") == Self.picture)
        #expect(downloads == 1)
    }

    /// Offline, or answered with something else than a picture, such as a page to sign in on.
    @Test(arguments: [nil, Data("<html>".utf8)])
    func aPictureThatCannotBeDownloadedAgainIsTheLastCopy(answer: Data?) async {
        let date = Date()
        Current.date = { date }
        var isAway = false
        let store = WidgetPictureElementsStore(directory: directory, download: { _, _ in
            guard isAway else { return Self.picture }
            guard let answer else { throw HAError.internal(debugDescription: "offline") }
            return answer
        })
        let server = Server.fake()
        _ = await store.picture(server: server, path: "/local/plan.png")

        isAway = true
        Current.date = { date.addingTimeInterval(2 * 24 * 60 * 60) }
        await #expect(store.picture(server: server, path: "/local/plan.png") == Self.picture)
        // One it never had is missing, not an error.
        await #expect(store.picture(server: server, path: "/local/other.png") == nil)
    }

    /// A picture uploaded from the dashboard's editor is named by a media id, not by an address.
    @Test func anUploadedPictureIsDownloadedFromTheAddressTheServerGives() async {
        let media = "media-source://image_upload/abc"
        var answer: Result<HAData, HAError> = .success(.dictionary(["url": "/api/image/serve/abc/original"]))
        let connection = WidgetStubConnection(respond: { _ in answer })
        var downloaded: [String] = []
        let store = WidgetPictureElementsStore(
            directory: directory,
            connection: { _ in connection },
            download: { _, url in
                downloaded.append(url.absoluteString)
                return Self.picture
            }
        )
        let server = Server.fake()
        await #expect(store.picture(server: server, path: media) == Self.picture)
        #expect(connection.sentCommands == ["media_source/resolve_media"])
        #expect(connection.sent.first?.data["media_content_id"] as? String == media)
        #expect(downloaded == ["/api/image/serve/abc/original"])

        // Kept under the id: the copy is found again without asking for the address.
        await #expect(store.picture(server: server, path: media) == Self.picture)
        #expect(connection.sent.count == 1)

        answer = .success(.empty)
        await #expect(store.picture(server: server, path: "media-source://image_upload/other") == nil)
        let unreachable = WidgetPictureElementsStore(directory: directory, connection: { _ in nil })
        await #expect(unreachable.picture(server: server, path: "media-source://image_upload/other") == nil)
    }

    @Test func theTimeTheStatesWereReadIsKeptForEachCard() {
        let store = WidgetPictureElementsStore(directory: directory)
        #expect(store.statesDate(card: card) == nil)

        let date = Date(timeIntervalSinceReferenceDate: 800_000_000.25)
        Current.date = { date }
        store.statesWereRead(card: card)
        #expect(store.statesDate(card: card) == date)

        var other = card
        other.ordinal = 1
        #expect(store.statesDate(card: other) == nil)
    }

    @Test(arguments: [
        ("/local/plan.png", true),
        ("https://example.com/plan.png", false),
        ("//example.com/plan.png", false),
    ])
    func onlyTheServerItselfIsSentTheToken(path: String, needsAuth: Bool) throws {
        let url = try #require(URL(string: path))
        #expect(WidgetPictureElementsStore.needsAuthentication(url) == needsAuth)
    }
}
