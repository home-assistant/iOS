import Foundation
import Shared
import Testing

struct AppConstantsTests {
    @Test func testInvitationURL() async throws {
        let serverURL = URL(string: "https://demo.home-assistant.io")!
        let expected = "https://my.home-assistant.io/invite/#url=https://demo.home-assistant.io"
        let result = AppConstants.invitationURL(serverURL: serverURL)?.absoluteString
        assert(result == expected, "Expected \(expected), got \(String(describing: result))")
    }

    @Test func testWebURLs() async throws {
        assert(AppConstants.WebURLs.homeAssistant.absoluteString == "https://www.home-assistant.io")
        assert(
            AppConstants.WebURLs.homeAssistantGetStarted
                .absoluteString == "https://www.home-assistant.io/installation/"
        )
        assert(AppConstants.WebURLs.companionAppDocs.absoluteString == "https://companion.home-assistant.io")
        assert(
            AppConstants.WebURLs.companionAppDocsTroubleshooting
                .absoluteString == "https://companion.home-assistant.io/docs/troubleshooting/errors"
        )
        assert(AppConstants.WebURLs.beta.absoluteString == "https://companion.home-assistant.io/app/ios/beta")
        assert(AppConstants.WebURLs.betaMac.absoluteString == "https://companion.home-assistant.io/app/ios/beta_mac")
        assert(AppConstants.WebURLs.review.absoluteString == "https://companion.home-assistant.io/app/ios/review")
        assert(
            AppConstants.WebURLs.reviewMac
                .absoluteString == "https://companion.home-assistant.io/app/ios/review_mac"
        )
        assert(AppConstants.WebURLs.translate.absoluteString == "https://companion.home-assistant.io/app/ios/translate")
        assert(AppConstants.WebURLs.forums.absoluteString == "https://community.home-assistant.io/")
        assert(AppConstants.WebURLs.chat.absoluteString == "https://companion.home-assistant.io/app/ios/chat")
        assert(AppConstants.WebURLs.twitter.absoluteString == "https://twitter.com/home_assistant")
        assert(AppConstants.WebURLs.facebook.absoluteString == "https://www.facebook.com/292963007723872")
        assert(AppConstants.WebURLs.repo.absoluteString == "https://companion.home-assistant.io/app/ios/repo")
        assert(AppConstants.WebURLs.issues.absoluteString == "https://companion.home-assistant.io/app/ios/issues")
        assert(
            AppConstants.WebURLs.companionAppConnectionSecurityLevel
                .absoluteString == "https://companion.home-assistant.io/docs/getting_started/connection-security-level"
        )
        assert(
            AppConstants.WebURLs.companionLocalPush
                .absoluteString == "https://companion.home-assistant.io/app/ios/local-push"
        )
        assert(
            AppConstants.WebURLs.nfcDocs
                .absoluteString == "https://companion.home-assistant.io/app/ios/nfc"
        )
    }

    @Test func testServerPaths() {
        #expect(AppConstants.ServerPaths.appIcon(slug: "core_mosquitto") == "/api/hassio/addons/core_mosquitto/icon")
    }

    @Test func testQueryItemsRawValues() async throws {
        assert(AppConstants.QueryItems.openMoreInfoDialog.rawValue == "more-info-entity-id")
        assert(AppConstants.QueryItems.isComingFromAppIntent.rawValue == "isComingFromAppIntent")
    }

    @Test func testOpenEntityDeeplinkURL() async throws {
        let entityId = "light.living_room"
        let serverId = "server123"
        let result = AppConstants.openEntityDeeplinkURL(entityId: entityId, serverId: serverId)?.absoluteString

        // Verify the URL contains empty path (navigate/?) and correct query params
        assert(result?.contains("navigate/?") == true, "URL should contain navigate/? with empty path")
        assert(
            result?.contains("more-info-entity-id=\(entityId)") == true,
            "URL should contain more-info-entity-id query parameter"
        )
        assert(result?.contains("server=\(serverId)") == true, "URL should contain server query parameter")
        assert(
            result?.contains("avoidUnnecessaryReload=true") == true,
            "URL should contain avoidUnnecessaryReload=true"
        )
        assert(
            result?.contains("isComingFromAppIntent=true") == true,
            "URL should contain isComingFromAppIntent=true"
        )
    }

    @Test func testOpenEntityDestinationURLOpensMoreInfoDialogForEveryDomain() async throws {
        let serverId = "server123"
        for entityId in ["camera.porch", "light.living_room", "sensor.temperature"] {
            let result = AppConstants.openEntityDestinationURL(entityId: entityId, serverId: serverId)
            #expect(result != nil, "\(entityId) should have a destination")
            #expect(result == AppConstants.openEntityDeeplinkURL(entityId: entityId, serverId: serverId))
            #expect(result?.host == "navigate")
            #expect(result?.absoluteString.contains("more-info-entity-id=\(entityId)") == true)
        }
    }

    @Test func testOpenEntityOrCameraDestinationURLOpensTheCameraPlayerForCameras() async throws {
        let result = try #require(
            AppConstants.openEntityOrCameraDestinationURL(entityId: "camera.porch", serverId: "server123")
        )
        let queryItems = URLComponents(url: result, resolvingAgainstBaseURL: false)?.queryItems ?? []

        #expect(result.host == AppConstants.cameraDeeplinkHost)
        #expect(queryItems.first(where: { $0.name == "entityId" })?.value == "camera.porch")
        #expect(queryItems.first(where: { $0.name == "serverId" })?.value == "server123")
    }

    @Test func testOpenEntityOrCameraDestinationURLOpensMoreInfoForEverythingElse() async throws {
        for entityId in ["light.living_room", "sensor.camera_battery"] {
            let result = AppConstants.openEntityOrCameraDestinationURL(entityId: entityId, serverId: "server123")
            #expect(result == AppConstants.openEntityDestinationURL(entityId: entityId, serverId: "server123"))
        }
    }

    @Test func testOpenEntityMoreInfoDeeplinkURL() async throws {
        let entityId = "light.living_room"
        let result = AppConstants.openEntityMoreInfoDeeplinkURL(entityId: entityId)?.absoluteString

        assert(result?.contains("navigate/?") == true, "URL should contain navigate/? with empty path")
        assert(
            result?.contains("more-info-entity-id=\(entityId)") == true,
            "URL should contain more-info-entity-id query parameter"
        )
        assert(
            result?.contains("isComingFromAppIntent") == false,
            "Minimal URL should not contain isComingFromAppIntent"
        )
        assert(result?.contains("server=") == false, "Minimal URL should not contain a server query parameter")
        assert(
            result?.contains("avoidUnnecessaryReload") == false,
            "Minimal URL should not contain avoidUnnecessaryReload"
        )
        assert(
            result?.contains("widgetAuthenticity") == false,
            "Minimal URL should not contain widgetAuthenticity"
        )
    }

    @Test func testPageDeeplinkURL() {
        let result = AppConstants.pageDeeplinkURL(path: "lovelace/0?edit=1")?.absoluteString

        #expect(result == "\(AppConstants.deeplinkURL.absoluteString)navigate/lovelace/0?edit=1")
    }

    @Test func testPageDeeplinkURLWithServer() {
        let result = AppConstants.pageDeeplinkURL(path: "lovelace/0", serverName: "My Home")?.absoluteString

        #expect(result == "\(AppConstants.deeplinkURL.absoluteString)navigate/lovelace/0?server=My%20Home")
    }

    @Test func testOpenEntityMoreInfoDeeplinkURLWithServer() async throws {
        let entityId = "light.living_room"
        let result = AppConstants.openEntityMoreInfoDeeplinkURL(entityId: entityId, serverName: "My Home")?
            .absoluteString

        assert(
            result?.contains("more-info-entity-id=\(entityId)") == true,
            "URL should contain more-info-entity-id query parameter"
        )
        assert(
            result?.contains("isComingFromAppIntent") == false,
            "URL should not contain isComingFromAppIntent"
        )
        assert(result?.contains("server=My%20Home") == true, "URL should contain the URL-encoded server name")
    }

    @available(iOS 16.0, *)
    @Test func testTodoListAddItemURL() async throws {
        let listId = "todo.shopping_list"
        let serverId = "server123"
        let url = AppConstants.todoListAddItemURL(listId: listId, serverId: serverId)
        assert(url != nil, "Expected URL to be created for valid listId and serverId")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        assert(components?.scheme == AppConstants.deeplinkURL.scheme, "URL should use the app deeplink scheme")
        assert(components?.host == "navigate", "URL host should be navigate")
        assert(components?.path == "/todo", "URL path should be /todo")

        let queryItems = components?.queryItems ?? []
        let queryValues = Dictionary(uniqueKeysWithValues: queryItems.map { ($0.name, $0.value) })
        assert(queryValues["entity_id"] == listId, "URL should include entity_id query item")
        assert(queryValues["serverId"] == serverId, "URL should include serverId query item")
        assert(queryValues["add_item"] == "true", "URL should include add_item query item set to true as String")
    }

    @available(iOS 16.0, *)
    @Test func testTodoListOpenURL() async throws {
        let listId = "todo.shopping_list"
        let serverId = "server123"
        let url = AppConstants.todoListOpenURL(listId: listId, serverId: serverId)
        assert(url != nil, "Expected URL to be created for valid listId and serverId")

        let components = URLComponents(url: url!, resolvingAgainstBaseURL: false)
        assert(components?.scheme == AppConstants.deeplinkURL.scheme, "URL should use the app deeplink scheme")
        assert(components?.host == "navigate", "URL host should be navigate")
        assert(components?.path == "/todo", "URL path should be /todo")

        let queryItems = components?.queryItems ?? []
        let queryValues = Dictionary(uniqueKeysWithValues: queryItems.map { ($0.name, $0.value) })
        assert(queryValues["entity_id"] == listId, "URL should include entity_id query item")
        assert(queryValues["serverId"] == serverId, "URL should include serverId query item")
        assert(queryValues["add_item"] == nil, "URL should not include add_item in query item")
    }

    @available(iOS 16.0, *)
    @Test func testFirebaseURL() async throws {
        assert(
            AppConstants.Firebase.pushURLString == "https://mobile-apps.home-assistant.io/api/sendPushNotification",
            "Firebase push URL should match expected value"
        )
    }

    @Test func testNormalizedNavigationDestination() async throws {
        func normalized(_ raw: String) -> String { AppConstants.normalizedNavigationDestination(raw) }

        // Rooted HA path — unchanged.
        assert(normalized("/map/0") == "/map/0")
        // Slash-less HA path — rooted so it still navigates the frontend.
        assert(normalized("map/0") == "/map/0")
        // Deep links are left untouched — the URL handler processes them as deep links.
        assert(normalized("homeassistant://navigate/map/0") == "homeassistant://navigate/map/0")
        assert(normalized("homeassistant-dev://navigate/map/0") == "homeassistant-dev://navigate/map/0")
        // External URLs — untouched so they open in the browser.
        assert(normalized("https://google.com") == "https://google.com")
        assert(normalized("https://www.google.com") == "https://www.google.com")
        // Other schemes — untouched.
        assert(normalized("mailto:a@b.com") == "mailto:a@b.com")
    }
}
