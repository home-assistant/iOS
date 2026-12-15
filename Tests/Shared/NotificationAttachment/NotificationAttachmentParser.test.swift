import Foundation
@testable import Shared
import Testing
import UniformTypeIdentifiers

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
}
