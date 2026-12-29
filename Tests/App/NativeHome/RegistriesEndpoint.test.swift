import AppIntents
import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing
import UniformTypeIdentifiers

/// The registries' REST App Intent sends only the three requests the pages send over REST: an
/// entry deleted, an entry reloaded, a picture uploaded as a file of a kind the server takes.
struct RegistriesEndpointTests {
    @Test func endpointsAndTheirMethodsAreTheFrontends() {
        #expect(RegistriesEndpoint.allCases.map(\.rawValue) == [
            "delete_config_entry", "reload_config_entry", "upload_image",
        ])
        #expect(RegistriesEndpoint.allCases.map(\.method) == ["DELETE", "POST", "POST"])
        #expect(RegistriesEndpoint.allCases.map(\.takesFile) == [false, false, true])
        #expect(RegistriesImageContentType.allCases.map(\.rawValue) == ["image/png", "image/jpeg", "image/gif"])
        #expect(RegistriesRESTRefusal.allCases.map(\.rawValue) == ["unexpected_file", "invalid_file"])
    }

    @Test func thePagesRESTRequestsAreTheOnesSent() throws {
        let expected: [RegistriesEndpoint] = [.deleteConfigEntry, .reloadConfigEntry, .uploadImage]
        for (request, endpoint) in zip(RegistriesServerRequest.restSamples, expected) {
            #expect(request.command == nil)
            let method = try #require(request.method?.rawValue)
            let path = try #require(request.path)
            let allowed = try #require(RegistriesEndpoint.request(method: method, path: path))
            #expect(allowed.endpoint == endpoint)
            #expect(allowed.components == path.split(separator: "/").map(String.init))
            #expect(HomeAssistantRESTClient.Method(rawValue: method) != nil)
        }
        // Every method the kit sends a registries' request with is one the endpoints take.
        #expect(Set(RegistriesHTTPMethod.allCases.map(\.rawValue)) == Set(RegistriesEndpoint.allCases.map(\.method)))
    }

    @Test func everyKindOfPictureThePagesSendIsOneTheIntentUploads() {
        let kinds = RegistriesPictureType.allCases.filter { $0 != .unknown }.map(\.rawValue)
        #expect(Set(kinds) == Set(RegistriesImageContentType.allCases.map(\.rawValue)))
    }

    @Test(arguments: [
        ("POST", "config/config_entries/entry/abc"),
        ("GET", "config/config_entries/entry/abc"),
        ("DELETE", "config/config_entries/entry/abc/reload"),
        ("GET", "config/config_entries/entry/abc/reload"),
        ("POST", "config/config_entries/entry/abc/unload"),
        ("POST", "config/config_entries/entry/abc/reload/now"),
        ("DELETE", "config/config_entries/entry"),
        ("DELETE", "config/config_entries/entry/"),
        ("DELETE", "config/config_entries/entry/a b"),
        ("DELETE", "config/config_entries/entry/../flow/abc"),
        ("DELETE", "config/config_entries/entry/abc?force=1"),
        ("DELETE", "/config/config_entries/entry/abc"),
        ("DELETE", "config//config_entries/entry/abc"),
        ("DELETE", "config/config_entries/flow/abc"),
        ("GET", "image/upload"),
        ("DELETE", "image/upload"),
        ("POST", "image/upload/extra"),
        ("POST", "image/upload#x"),
        ("POST", "services/homeassistant/restart"),
        ("PUT", "image/upload"),
    ])
    func anythingElseIsRefused(method: String, path: String) {
        #expect(RegistriesEndpoint.request(method: method, path: path) == nil)
    }

    // MARK: - The file

    private func picture(_ bytes: Int = 4, name: String = "picture.png") -> IntentFile {
        IntentFile(data: Data(repeating: 7, count: bytes), filename: name, type: .png)
    }

    @Test func anUploadIsSentItsPictureOfAKindTheServerTakes() throws {
        let upload = try RegistriesRESTAppIntent.upload(for: .uploadImage, file: picture(), contentType: "image/png")
            .get()
        #expect(upload == HomeAssistantRESTClient.FormFile(
            data: Data(repeating: 7, count: 4),
            fileName: "picture.png",
            contentType: "image/png"
        ))
    }

    @Test func anUploadWithoutAPictureTheServerTakesIsRefused() {
        let upload = RegistriesRESTAppIntent.upload
        #expect(upload(.uploadImage, nil, "image/png") == .failure(.invalidFile))
        #expect(upload(.uploadImage, picture(), nil) == .failure(.invalidFile))
        #expect(upload(.uploadImage, picture(), "image/svg+xml") == .failure(.invalidFile))
        #expect(upload(.uploadImage, picture(), "text/html") == .failure(.invalidFile))
        #expect(upload(.uploadImage, picture(0), "image/png") == .failure(.invalidFile))
        #expect(
            upload(.uploadImage, picture(RegistriesRESTAppIntent.maximumUploadSize + 1), "image/png")
                == .failure(.invalidFile)
        )
    }

    @Test(arguments: [RegistriesEndpoint.deleteConfigEntry, .reloadConfigEntry])
    func anEntrysRequestIsSentNoFile(endpoint: RegistriesEndpoint) throws {
        let upload = try RegistriesRESTAppIntent.upload(for: endpoint, file: nil, contentType: nil).get()
        #expect(upload == nil)
        #expect(
            RegistriesRESTAppIntent.upload(for: endpoint, file: picture(), contentType: "image/png")
                == .failure(.unexpectedFile)
        )
        #expect(
            RegistriesRESTAppIntent.upload(for: endpoint, file: nil, contentType: "image/png")
                == .failure(.unexpectedFile)
        )
    }

    // MARK: - The form

    @Test func aFileIsTheFilePartOfAMultipartForm() throws {
        let file = HomeAssistantRESTClient.FormFile(
            data: Data("PNG".utf8),
            fileName: "picture.png",
            contentType: "image/png"
        )
        let body = try #require(String(data: file.multipartBody(boundary: "B"), encoding: .utf8))
        #expect(
            body == "--B\r\nContent-Disposition: form-data; name=\"file\"; filename=\"picture.png\"\r\n"
                + "Content-Type: image/png\r\n\r\nPNG\r\n--B--\r\n"
        )
        #expect(HomeAssistantRESTClient.FormFile.contentType(boundary: "B") == "multipart/form-data; boundary=B")
        let boundaries = (0 ..< 3).map { _ in HomeAssistantRESTClient.FormFile.newBoundary() }
        #expect(Set(boundaries).count == 3)
    }

    @Test func aFilesNameCannotEndItsHeaderEarly() {
        let file = HomeAssistantRESTClient.FormFile(
            data: Data(),
            fileName: "a\"; name=\"other\r\nX-Injected: 1.png",
            contentType: "image/png"
        )
        #expect(!file.headerFileName.contains("\""))
        #expect(!file.headerFileName.contains("\r"))
        #expect(!file.headerFileName.contains("\n"))
    }
}
