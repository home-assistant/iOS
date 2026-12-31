import Foundation
import HADashboardUIKit
@testable import HomeAssistant
import Testing
import UIKit

/// The pictures of a server's Markdown: where each is fetched from, and what is made of the answer.
struct NativeHomeMarkdownPicturesTests {
    /// What was asked for, of the server and of other hosts.
    private actor Requests {
        private(set) var paths: [String] = []
        private(set) var urls: [URL] = []

        func add(path: String) {
            paths.append(path)
        }

        func add(url: URL) {
            urls.append(url)
        }
    }

    private static let png: Data = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2)).pngData { context in
        UIColor.red.setFill()
        context.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
    }

    private static let svg = Data(#"<svg width="30" height="20"><rect width="30" height="20"/></svg>"#.utf8)

    private func pictures(_ requests: Requests, answer: Data? = NativeHomeMarkdownPicturesTests.png)
        -> NativeHomeMarkdownPictures {
        NativeHomeMarkdownPictures(
            loadRemotePicture: { url in
                await requests.add(url: url)
                return answer
            },
            loadServerPicture: { path in
                await requests.add(path: path)
                return answer
            }
        )
    }

    @Test(arguments: [
        ("/api/homekit/pairingqr?entry-secret", "/api/homekit/pairingqr?entry-secret"),
        ("local/house.png", "/local/house.png"),
        // A host that leaves the scheme to the page's is read against the server's address.
        ("//example.com/cat.png", "//example.com/cat.png"),
    ])
    func aPathIsFetchedFromTheServer(address: String, path: String) async {
        let requests = Requests()

        let picture = await pictures(requests).picture(at: address)

        #expect(picture != nil)
        await #expect(requests.paths == [path])
        await #expect(requests.urls.isEmpty)
    }

    @Test(arguments: [
        ("https://example.com/cat.png", "https://example.com/cat.png"),
        ("HTTP://example.com/cat.png", "HTTP://example.com/cat.png"),
    ])
    func anotherHostsPictureIsFetchedFromItWithoutTheServer(address: String, url: String) async {
        let requests = Requests()

        let picture = await pictures(requests).picture(at: address)

        #expect(picture != nil)
        await #expect(requests.urls.map(\.absoluteString) == [url])
        await #expect(requests.paths.isEmpty)
    }

    @Test(arguments: ["file:///etc/hosts", "data:image/png;base64,AAAA", "javascript:alert(1)"])
    func anAddressThatIsNeitherIsNotFetched(address: String) async {
        let requests = Requests()

        let picture = await pictures(requests).picture(at: address)

        #expect(picture == nil)
        await #expect(requests.paths.isEmpty)
        await #expect(requests.urls.isEmpty)
    }

    @Test func aVectorPictureIsDrawn() async {
        let picture = await pictures(Requests(), answer: Self.svg).picture(at: "/api/homekit/pairingqr?a-b")

        #expect(picture?.size == CGSize(width: 30, height: 20))
    }

    @Test(arguments: [nil, Data("not a picture".utf8)])
    func whatIsNoPictureGivesNone(answer: Data?) async {
        let pictures = pictures(Requests(), answer: answer)

        await #expect(pictures.picture(at: "/local/house.png") == nil)
        #expect(pictures.loader.cachedImage(at: "/local/house.png") == nil)
    }

    @Test func aPictureFetchedOnceIsAtHandFromThenOn() async {
        let pictures = pictures(Requests())
        #expect(pictures.loader.cachedImage(at: "/local/house.png") == nil)

        let picture = await pictures.loader.image(at: "/local/house.png")

        #expect(picture != nil)
        #expect(pictures.loader.cachedImage(at: "/local/house.png") === picture)
        #expect(pictures.loader.cachedImage(at: "/local/other.png") == nil)
    }
}
