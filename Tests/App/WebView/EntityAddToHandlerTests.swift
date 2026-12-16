@testable import HomeAssistant
import PromiseKit
import Shared
import UIKit
import XCTest

@MainActor
final class EntityAddToHandlerTests: XCTestCase {
    private var originalTags: TagManager!
    private var tags: MockTagManager!

    override func setUp() {
        super.setUp()
        originalTags = Current.tags
        tags = MockTagManager()
        Current.tags = tags
    }

    override func tearDown() {
        Current.tags = originalTags
        super.tearDown()
    }

    func testDeeplinkActionPresentsTheDeeplinkSheetForTheEntity() throws {
        let webView = MockWebViewController()
        let sut = EntityAddToHandler(webViewController: webView)
        let executed = expectation(description: "deeplink action executed")

        sut.execute(action: DeeplinkAction(), entityId: "light.kitchen").done {
            executed.fulfill()
        }.cauterize()
        wait(for: [executed], timeout: 10.0)

        XCTAssertTrue(webView.presentOverlayControllerCalled)
        let controller = try XCTUnwrap(webView.overlayedController)
        XCTAssertTrue(String(describing: type(of: controller)).contains("DeeplinkView"))
    }

    func testNFCTagActionWritesTheEntityDeeplinkToATag() throws {
        let webView = MockWebViewController()
        let sut = EntityAddToHandler(webViewController: webView)
        let executed = expectation(description: "nfc tag action executed")

        sut.execute(action: NFCTagAction(), entityId: "light.kitchen").done {
            executed.fulfill()
        }.cauterize()
        wait(for: [executed], timeout: 10.0)

        let expectedURL = try XCTUnwrap(DeeplinkTarget.entity(id: "light.kitchen").url(serverName: nil))
        XCTAssertEqual(tags.writtenDeeplinks, [expectedURL])
        XCTAssertEqual(
            tags.writeDeeplinkAlertMessages,
            [L10n.Nfc.Write.Deeplink.startMessage(Current.device.inspecificModel())]
        )
        // The system NFC sheet is the whole interaction, so nothing of ours is presented on top of it.
        XCTAssertFalse(webView.presentOverlayControllerCalled)
    }

    func testNFCTagActionFailsWhenTheTagCannotBeWritten() {
        tags.writeDeeplinkResult = .init(error: TagManagerError.invalidURL)
        let webView = MockWebViewController()
        let sut = EntityAddToHandler(webViewController: webView)
        let failed = expectation(description: "nfc tag action failed")

        sut.execute(action: NFCTagAction(), entityId: "light.kitchen").catch { error in
            XCTAssertEqual(error as? TagManagerError, .invalidURL)
            failed.fulfill()
        }
        wait(for: [failed], timeout: 10.0)
    }

    func testActionsForEntityIncludesNFCTagActionWhenNFCIsAvailable() {
        tags.isNFCAvailable = true
        let webView = MockWebViewController()
        let sut = EntityAddToHandler(webViewController: webView)
        let resolved = expectation(description: "actions resolved")

        sut.actionsForEntity(entityId: "light.kitchen").done { actions in
            XCTAssertTrue(actions.contains { $0.actionType == EntityAddToActionType.nfcTag.rawValue })
            resolved.fulfill()
        }.cauterize()
        wait(for: [resolved], timeout: 10.0)
    }

    func testActionsForEntityOmitsNFCTagActionWhenNFCIsUnavailable() {
        tags.isNFCAvailable = false
        let webView = MockWebViewController()
        let sut = EntityAddToHandler(webViewController: webView)
        let resolved = expectation(description: "actions resolved")

        sut.actionsForEntity(entityId: "light.kitchen").done { actions in
            XCTAssertFalse(actions.contains { $0.actionType == EntityAddToActionType.nfcTag.rawValue })
            XCTAssertTrue(actions.contains { $0.actionType == EntityAddToActionType.deeplink.rawValue })
            resolved.fulfill()
        }.cauterize()
        wait(for: [resolved], timeout: 10.0)
    }

    func testActionsForEntityOmitsBothLinkActionsForAnUnknownDomain() {
        let webView = MockWebViewController()
        let sut = EntityAddToHandler(webViewController: webView)
        let resolved = expectation(description: "actions resolved")

        sut.actionsForEntity(entityId: "not_a_domain.kitchen").done { actions in
            XCTAssertFalse(actions.contains { $0.actionType == EntityAddToActionType.nfcTag.rawValue })
            XCTAssertFalse(actions.contains { $0.actionType == EntityAddToActionType.deeplink.rawValue })
            resolved.fulfill()
        }.cauterize()
        wait(for: [resolved], timeout: 10.0)
    }

    func testWatchComplicationActionPresentsTheComplicationBuilderForTheEntity() throws {
        let webView = MockWebViewController()
        let sut = EntityAddToHandler(webViewController: webView)
        let executed = expectation(description: "watch complication action executed")

        sut.execute(action: WatchComplicationAction(), entityId: "sensor.battery").done {
            executed.fulfill()
        }.cauterize()
        wait(for: [executed], timeout: 10.0)

        XCTAssertTrue(webView.presentOverlayControllerCalled)
        let controller = try XCTUnwrap(webView.overlayedController)
        XCTAssertTrue(String(describing: type(of: controller)).contains("WatchComplicationBuilderEditView"))
    }

    func testActionsForEntityIncludesWatchComplicationActionForAnyDomain() {
        let webView = MockWebViewController()
        let sut = EntityAddToHandler(webViewController: webView)
        let resolved = expectation(description: "actions resolved")

        // The builder's entity picker has no domain filter, so even a domain the app does not model
        // (no watch row, no CarPlay row) can still be a complication.
        sut.actionsForEntity(entityId: "not_a_domain.kitchen").done { actions in
            XCTAssertTrue(actions.contains { $0.actionType == EntityAddToActionType.watchComplication.rawValue })
            resolved.fulfill()
        }.cauterize()
        wait(for: [resolved], timeout: 10.0)
    }

    func testWatchComplicationActionSurvivesTheRoundTripThroughTheFrontend() throws {
        let external = try ExternalEntityAddToAction.from(action: WatchComplicationAction())

        XCTAssertEqual(external.name, L10n.WebView.AddTo.Option.WatchComplication.title)
        XCTAssertEqual(external.mdiIcon, "mdi:watch-variant")
        XCTAssertTrue(external.enabled)

        let decoded = try ExternalEntityAddToAction.toAction(from: external.appPayload)
        XCTAssertEqual(decoded.actionType, EntityAddToActionType.watchComplication.rawValue)
        XCTAssertTrue(decoded is WatchComplicationAction)
    }

    func testEncodingAWatchComplicationActionOfTheWrongTypeFails() {
        XCTAssertThrowsError(try ExternalEntityAddToAction.from(action: MismatchedWatchComplicationAction())) { error in
            XCTAssertEqual(error as? EntityAddToError, .encodingFailed)
        }
    }

    func testNFCTagActionSurvivesTheRoundTripThroughTheFrontend() throws {
        let external = try ExternalEntityAddToAction.from(action: NFCTagAction())

        XCTAssertEqual(external.name, L10n.WebView.AddTo.Option.NfcTag.title)
        XCTAssertEqual(external.mdiIcon, "mdi:nfc-variant")
        XCTAssertTrue(external.enabled)

        let decoded = try ExternalEntityAddToAction.toAction(from: external.appPayload)
        XCTAssertEqual(decoded.actionType, EntityAddToActionType.nfcTag.rawValue)
        XCTAssertTrue(decoded is NFCTagAction)
    }

    /// On the Mac an entity can go in the window's toolbar, and the widget picker gets a navigation bar of
    /// its own to close it from.
    func testOnTheMacEntitiesCanGoInTheToolbarAndTheWidgetPickerHasANavigationBar() throws {
        let previousIsCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousIsCatalyst }
        let webView = MockWebViewController()
        let sut = EntityAddToHandler(webViewController: webView)

        let listed = expectation(description: "actions listed")
        var actions: [any EntityAddToAction] = []
        sut.actionsForEntity(entityId: "light.kitchen").done {
            actions = $0
            listed.fulfill()
        }.cauterize()
        wait(for: [listed], timeout: 10.0)
        XCTAssertTrue(actions.contains { $0 is MacToolbarItemAction })
        XCTAssertFalse(actions.contains { $0 is CarPlayQuickAccessAction })

        let executed = expectation(description: "widget action executed")
        sut.execute(action: CustomWidgetAction(), entityId: "light.kitchen").done {
            executed.fulfill()
        }.cauterize()
        wait(for: [executed], timeout: 10.0)

        let navigationController = try XCTUnwrap(webView.overlayedController as? UINavigationController)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = navigationController
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        navigationController.view.layoutIfNeeded()
        XCTAssertNotNil(navigationController.topViewController)
    }
}

/// Claims the watch complication action type without being the watch complication action, so the
/// type-erased encoder has a mismatch to refuse.
private struct MismatchedWatchComplicationAction: EntityAddToAction {
    var mdiIcon: String { "mdi:alert" }
    var actionType: String { EntityAddToActionType.watchComplication.rawValue }
    func text() -> String { "" }
}
