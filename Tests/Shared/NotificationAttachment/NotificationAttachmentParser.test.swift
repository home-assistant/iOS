import Foundation
@testable import Shared
import SharedTesting
import Testing
import UIKit
import UniformTypeIdentifiers
import UserNotifications

@Suite(.isolatedEnvironment)
struct NotificationAttachmentParserTests {
    private static let info = NotificationAttachmentInfo(
        url: URL(string: "https://example.com/a.png")!,
        needsAuth: false,
        typeHint: nil,
        hideThumbnail: nil,
        lazy: false
    )

    @Test(arguments: [
        ("aiff", UTType.aiff.identifier),
        ("avi", UTType.avi.identifier),
        ("gif", UTType.gif.identifier),
        ("jpeg", UTType.jpeg.identifier),
        ("JPG", UTType.jpeg.identifier),
        ("mp3", UTType.mp3.identifier),
        ("mpeg", UTType.mpeg.identifier),
        ("mpeg2", UTType.mpeg2Video.identifier),
        ("mpeg4", UTType.mpeg4Movie.identifier),
        ("mpeg4audio", UTType.mpeg4Audio.identifier),
        ("png", UTType.png.identifier),
        ("waveformaudio", UTType.wav.identifier),
        ("public.heic", "public.heic"),
    ])
    func contentTypesMapToTheirIdentifier(name: String, identifier: String) {
        #expect(NotificationAttachmentInfo.contentType(for: name) as String == identifier)
    }

    @Test func resultsCompareByOutcome() {
        let other = NotificationAttachmentInfo(
            url: URL(string: "https://example.com/b.png")!,
            needsAuth: true,
            typeHint: nil,
            hideThumbnail: true,
            lazy: true
        )
        #expect(NotificationAttachmentParserResult.fulfilled(Self.info) == .fulfilled(Self.info))
        #expect(NotificationAttachmentParserResult.fulfilled(Self.info) != .fulfilled(other))
        #expect(NotificationAttachmentParserResult.fulfilled(Self.info) != .missing)
        #expect(NotificationAttachmentParserResult.missing != .rejected(URLError(.badURL)))
        #expect(
            NotificationAttachmentParserResult.rejected(URLError(.badURL))
                == .rejected(URLError(.badURL))
        )
    }

    @Test func parserErrorsDescribeThemselves() {
        #expect(
            NotificationAttachmentParserURL.URLError.noURL.errorDescription
                == L10n.NotificationService.Parser.Url.noUrl
        )
        #expect(
            NotificationAttachmentParserURL.URLError.invalidURL.errorDescription
                == L10n.NotificationService.Parser.Url.invalidUrl
        )
        #expect(
            NotificationAttachmentParserCamera.CameraError.invalidEntity.errorDescription
                == L10n.NotificationService.Parser.Camera.invalidEntity
        )
    }

    @Test(arguments: [
        ("https://example.com/event_2.jpg", true),
        ("https://example.com/event_2.jpeg", true),
        ("https://example.com/event_2.png", true),
        ("https://example.com/event_2.gif", true),
        ("https://example.com/event_2.heic", true),
        ("https://example.com/clip.mp4", false),
        ("https://example.com/clip.mov", false),
        ("https://example.com/sound.mp3", false),
        ("https://example.com/sound.wav", false),
        ("https://example.com/stream.m3u8", false),
        ("https://example.com/attachment", false),
    ])
    func imageAttachmentDetectedFromURLExtension(urlString: String, isImage: Bool) throws {
        let content = UNMutableNotificationContent()
        let url = try #require(URL(string: urlString))
        #expect(content.isImageAttachment(at: url) == isImage)
    }

    @Test(arguments: [
        ("jpeg", true),
        ("png", true),
        ("gif", true),
        ("public.heic", true),
        ("mpeg4", false),
        ("mp3", false),
        ("waveformaudio", false),
    ])
    func imageAttachmentDetectedFromPayloadContentType(contentType: String, isImage: Bool) throws {
        let content = UNMutableNotificationContent()
        content.userInfo = ["attachment": ["url": "/local/images/event", "content-type": contentType]]
        let url = try #require(URL(string: "file:///tmp/extensionless-attachment"))
        #expect(content.isImageAttachment(at: url) == isImage)
    }

    @Test func imageAttachmentDetectedFromUNNotificationAttachmentType() throws {
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("ha-image-test-\(UUID().uuidString).dat")
        let jpegData = UIGraphicsImageRenderer(size: CGSize(width: 10, height: 10))
            .jpegData(withCompressionQuality: 0.8) { context in
                UIColor.blue.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
            }
        try jpegData.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let attachment = try UNNotificationAttachment(
            identifier: "test-jpeg",
            url: tempURL,
            options: [UNNotificationAttachmentOptionsTypeHintKey: UTType.jpeg.identifier]
        )
        let content = UNMutableNotificationContent()
        content.attachments = [attachment]

        #expect(content.isImageAttachment(at: attachment.url))
    }

    @Test func nonImageUNNotificationAttachmentTypeTakesPrecedenceOverURLAndPayloadHints() throws {
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("ha-video-test-\(UUID().uuidString).png")
        let pngData = UIGraphicsImageRenderer(size: CGSize(width: 10, height: 10)).pngData { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 10, height: 10))
        }
        try pngData.write(to: tempURL)
        defer { try? FileManager.default.removeItem(at: tempURL) }

        let attachment = try UNNotificationAttachment(
            identifier: "test-video",
            url: tempURL,
            options: [UNNotificationAttachmentOptionsTypeHintKey: UTType.mpeg4Movie.identifier]
        )
        let content = UNMutableNotificationContent()
        content.userInfo = ["attachment": ["url": "/local/clip.png", "content-type": "jpeg"]]
        content.attachments = [attachment]

        #expect(!content.isImageAttachment(at: attachment.url))
    }

    @Test func scriptURLFallsBackToPayloadContentTypeHint() throws {
        let content = UNMutableNotificationContent()
        content.userInfo = ["attachment": ["url": "/local/snapshot.php", "content-type": "jpeg"]]
        let url = try #require(URL(string: "https://example.com/snapshot.php"))

        #expect(content.isImageAttachment(at: url))
    }

    @Test(arguments: [
        ("https://example.com/lazy_video.jpg", "mpeg4"),
        ("https://example.com/lazy_audio.png", "mp3"),
        ("https://example.com/lazy_stream.jpg", "public.m3u-playlist"),
    ])
    func explicitPlayablePayloadHintTakesPrecedenceOverImageURLExtension(
        urlString: String,
        contentType: String
    ) throws {
        let content = UNMutableNotificationContent()
        content.userInfo = ["attachment": ["url": urlString, "content-type": contentType]]
        let url = try #require(URL(string: urlString))

        #expect(!content.isImageAttachment(at: url))
    }

    @Test(arguments: [
        "https://example.com/clip.mp4",
        "https://example.com/stream.m3u8",
    ])
    func playableMediaURLExtensionTakesPrecedenceOverConflictingImagePayloadHint(urlString: String) throws {
        let content = UNMutableNotificationContent()
        content.userInfo = ["attachment": ["url": urlString, "content-type": "jpeg"]]
        let url = try #require(URL(string: urlString))

        #expect(!content.isImageAttachment(at: url))
    }
}
