@testable import HomeAssistant

import Foundation
import GRDB
import HAKit
@testable import Shared
import SharedTesting
import Testing
import UIKit
import WidgetKit

/// The picture elements widget's entries, and the picker that lists the cards it can show.
///
/// `.isolatedEnvironment`: the database, servers, item info provider and API cache are installed
/// per test, and the stub connection answers the card and state requests on the test's own task.
@Suite(.isolatedEnvironment)
struct WidgetPictureElementsTimelineProviderTests {
    private static let serverId = WidgetPreviewSample.serverId
    private static let dashboard: [String: Any] = ["views": [["cards": [[
        "type": "picture-elements",
        "title": "Ground floor",
        "image": "/local/plan.png",
        "elements": [
            [
                "type": "state-icon", "entity": "light.preview", "tap_action": ["action": "toggle"],
                "style": ["left": "25%", "top": "50%"],
            ],
            [
                "type": "state-icon", "entity": "lock.front_door", "title": "Front door",
                "tap_action": ["action": "toggle"], "style": ["left": "75%", "top": "50%"],
            ],
        ],
    ]]]]]

    private let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    /// A path of its own for every test, so that none reads the states another one cached.
    private let dashboardPath = "plan-\(UUID().uuidString)"

    @available(iOS 17, *)
    private var provider: WidgetPictureElementsTimelineProvider {
        .init(store: .init(directory: directory, download: { _, _ in
            let format = UIGraphicsImageRendererFormat()
            format.scale = 1
            return UIGraphicsImageRenderer(size: .init(width: 200, height: 100), format: format).pngData { context in
                UIColor.blue.setFill()
                context.fill(CGRect(x: 0, y: 0, width: 200, height: 100))
            }
        }))
    }

    @available(iOS 17, *)
    private func configuration(picture: String = "/local/plan.png") -> WidgetPictureElementsAppIntent {
        let configuration = WidgetPictureElementsAppIntent()
        configuration.card = .init(id: reference(picture: picture).id, title: "Ground floor", dashboardTitle: "Plan")
        return configuration
    }

    private func reference(picture: String = "/local/plan.png") -> WidgetPictureElementsCardReference {
        .init(serverId: Self.serverId, dashboardPath: dashboardPath, picture: picture, title: "Ground floor")
    }

    // MARK: - Gallery

    /// The gallery and the placeholder draw the made-up flat, and ask the server for nothing.
    @available(iOS 17, *)
    @Test func theGalleryDrawsASampleAndReadsNothing() async throws {
        let connection = try install()
        let context = WidgetTestTimelineContext(family: .systemMedium, isPreview: true)

        let timeline = await provider.timeline(for: configuration(), in: context)
        let entry = try #require(timeline.entries.first)
        #expect(timeline.policy == .never)
        #expect(entry.picture != nil)
        #expect(entry.controls == WidgetPictureElementsSample.layout.controls)
        #expect(entry.states.count == entry.controls.count)

        let placeholder = provider.placeholder(in: WidgetTestTimelineContext())
        #expect(placeholder.controls == WidgetPictureElementsSample.layout.controls)
        #expect(connection.sent.isEmpty)
    }

    // MARK: - Timeline

    /// A widget nobody has picked a card for yet says so, without asking the server anything.
    @available(iOS 17, *)
    @Test func aWidgetWithoutACardAsksForOne() async throws {
        let connection = try install()

        let entry = await provider.snapshot(for: WidgetPictureElementsAppIntent(), in: WidgetTestTimelineContext())
        #expect(entry.card == nil)
        #expect(entry.picture == nil)
        #expect(connection.sent.isEmpty)
    }

    /// The card's picture, its icons and the states they show, reloaded after 15 minutes.
    @available(iOS 17, *)
    @Test func theTimelineDrawsTheCardWithItsStates() async throws {
        defer { removeStatesCache() }
        let connection = try install { request in
            switch request.type.command {
            case "lovelace/config":
                .success(HAData(value: Self.dashboard))
            case "states/light.preview":
                .success(HAData(value: ["state": "on", "attributes": [String: Any]()]))
            case "states/lock.front_door":
                .success(HAData(value: ["state": "locked", "attributes": [String: Any]()]))
            default:
                .failure(widgetStubUnexpected)
            }
        }
        Current.date = { Date(timeIntervalSince1970: 2_000_000) }

        let timeline = await provider.timeline(for: configuration(), in: WidgetTestTimelineContext())
        let entry = try #require(timeline.entries.first)
        #expect(timeline.policy == .after(Date(timeIntervalSince1970: 2_000_000 + 15 * 60)))
        #expect(entry.card?.dashboardPath == dashboardPath)
        #expect(entry.picture != nil)
        #expect(entry.geometry?.pictureSize == CGSize(width: 340, height: 170))
        #expect(entry.controls.map(\.entityId) == ["light.preview", "lock.front_door"])
        #expect(entry.states["light.preview"]?.rawState == "on")
        #expect(entry.states["lock.front_door"]?.rawState == "locked")
        #expect(Set(connection.sentCommands) == ["lovelace/config", "states/light.preview", "states/lock.front_door"])
        #expect(
            connection.sent.first { $0.type.command == "lovelace/config" }?.data["url_path"] as? String
                == dashboardPath
        )
    }

    /// A label is drawn as an icon, so VoiceOver is the one way to its value, which needs its unit.
    @available(iOS 17, *)
    @Test func aValueIsReadWithItsUnit() async throws {
        defer { removeStatesCache() }
        try install { request in
            switch request.type.command {
            case "lovelace/config":
                .success(HAData(value: ["views": [["cards": [[
                    "type": "picture-elements",
                    "title": "Ground floor",
                    "image": "/local/plan.png",
                    "elements": [[
                        "type": "state-label", "entity": "sensor.temperature",
                        "style": ["left": "25%", "top": "50%"],
                    ]],
                ]]]]]))
            case "states/sensor.temperature":
                .success(HAData(value: ["state": "21.5", "attributes": ["unit_of_measurement": "°C"]]))
            default:
                .failure(widgetStubUnexpected)
            }
        }

        let entry = await provider.snapshot(for: configuration(), in: WidgetTestTimelineContext())
        #expect(entry.states["sensor.temperature"]?.value == "21.5 °C")
    }

    /// The time on the widget is when the server last gave the states. A reload that could not
    /// reach it draws the states it had, and must not say they were just read.
    @available(iOS 17, *)
    @Test func theLastUpdateTimeIsWhenTheServerLastAnswered() async throws {
        defer { removeStatesCache() }
        var isOffline = false
        try install { request in
            switch request.type.command {
            case "lovelace/config":
                .success(HAData(value: Self.dashboard))
            case "states/light.preview" where !isOffline:
                .success(HAData(value: ["state": "on", "attributes": [String: Any]()]))
            default:
                .failure(widgetStubUnexpected)
            }
        }
        let read = Date(timeIntervalSince1970: 2_000_000)
        Current.date = { read }
        #expect(WidgetPictureElementsAppIntent().showLastUpdateTime)

        // The lock's state could not be read; the light's could, so the server was there.
        let first = await provider.snapshot(for: configuration(), in: WidgetTestTimelineContext())
        #expect(first.showLastUpdateTime)
        #expect(first.statesDate == read)
        #expect(first.states["light.preview"]?.rawState == "on")

        isOffline = true
        Current.date = { read.addingTimeInterval(600) }
        let later = await provider.snapshot(for: configuration(), in: WidgetTestTimelineContext())
        #expect(later.date == read.addingTimeInterval(600))
        #expect(later.states["light.preview"]?.rawState == "on")
        #expect(later.statesDate == read)

        let hidden = configuration()
        hidden.showLastUpdateTime = false
        let withoutTime = await provider.snapshot(for: hidden, in: WidgetTestTimelineContext())
        #expect(!withoutTime.showLastUpdateTime)

        // The background is the one chosen in the widget: the colors of the picture unless another is.
        #expect(first.background == .picture)
        #expect(first.edgeColors != nil)
        let white = configuration()
        white.background = .white
        let onWhite = await provider.snapshot(for: white, in: WidgetTestTimelineContext())
        #expect(onWhite.background == .white)

        // So are the numbered buttons, which are off unless they are turned on.
        #expect(!first.showNumberedButtons)
        let numbered = configuration()
        numbered.showNumberedButtons = true
        let withButtons = await provider.snapshot(for: numbered, in: WidgetTestTimelineContext())
        #expect(withButtons.showNumberedButtons)

        // And the way up of the picture: the fixture's is twice as wide as it is high.
        #expect(first.geometry?.pictureSize == CGSize(width: 340, height: 170))
        let turned = configuration()
        turned.rotation = .left
        let onItsSide = await provider.snapshot(for: turned, in: WidgetTestTimelineContext())
        #expect(onItsSide.geometry?.pictureSize == CGSize(width: 85, height: 170))
    }

    /// A picture without entities has nothing to read again, so it gets no reload control.
    @available(iOS 17, *)
    @Test func aPictureWithoutEntitiesHasNoReloadControl() async throws {
        let connection = try install { request in
            request.type.command == "lovelace/config"
                ? .success(HAData(value: ["views": [["cards": [
                    ["type": "picture-elements", "title": "Ground floor", "image": "/local/plan.png"],
                ]]]]))
                : .failure(widgetStubUnexpected)
        }

        let entry = await provider.snapshot(for: configuration(), in: WidgetTestTimelineContext())
        #expect(entry.picture != nil)
        #expect(!entry.showLastUpdateTime)
        #expect(entry.statesDate == nil)
        #expect(connection.sentCommands == ["lovelace/config"])
    }

    /// The card rarely names its icons, so VoiceOver reads the name the app has stored for the
    /// entity. A name the card does give is kept.
    @available(iOS 17, *)
    @Test func iconsWithoutANameTakeTheNameOfTheirEntity() async throws {
        defer { removeStatesCache() }
        try install { request in
            request.type.command == "lovelace/config"
                ? .success(HAData(value: Self.dashboard))
                : .failure(widgetStubUnexpected)
        }

        let entry = await provider.snapshot(for: configuration(), in: WidgetTestTimelineContext())
        let light = try #require(WidgetPreviewSample.entities.first { $0.magicItem.id == "light.preview" })
        #expect(entry.controls.map(\.name) == [light.info.name, "Front door"])
    }

    /// A card the dashboard no longer has, a dashboard that cannot be read, or a server that was
    /// removed, is not the same as a widget nobody has set up: the entry keeps its card, and says
    /// which of them it is, so the widget can say what to do.
    @available(iOS 17, *)
    @Test func aCardThatCannotBeShownKeepsTheWidgetConfigured() async throws {
        var isOffline = false
        try install { request in
            request.type.command == "lovelace/config" && !isOffline
                ? .success(HAData(value: Self.dashboard))
                : .failure(widgetStubUnexpected)
        }

        // The dashboard has a card, but not the one that was picked: it is not shown in its place.
        let goneCard = await provider.snapshot(
            for: configuration(picture: "/local/moved-out.png"),
            in: WidgetTestTimelineContext()
        )
        #expect(goneCard.card?.picture == "/local/moved-out.png")
        #expect(goneCard.isCardGone)
        #expect(goneCard.picture == nil)

        isOffline = true
        let unreadCard = await provider.snapshot(for: configuration(), in: WidgetTestTimelineContext())
        #expect(unreadCard.card != nil)
        #expect(!unreadCard.isCardGone)
        #expect(unreadCard.picture == nil)

        Current.servers = FakeServerManager()
        let missingServer = await provider.snapshot(for: configuration(), in: WidgetTestTimelineContext())
        #expect(missingServer.card?.serverId == Self.serverId)
        #expect(!missingServer.isCardGone)
        #expect(missingServer.picture == nil)
    }

    // MARK: - Picker

    /// The picker lists every picture elements card a widget can show, of every dashboard, named
    /// after the card.
    @available(iOS 17, *)
    @Test func thePickerListsTheCardsOfEveryDashboard() async throws {
        let connection = try install(panels: [
            ("Plan", dashboardPath, AppPanel.lovelaceComponent),
            ("Energy", "energy", "energy"),
        ]) { request in
            request.type.command == "lovelace/config" && request.data["url_path"] as? String == dashboardPath
                ? .success(HAData(value: ["views": [["cards": [
                    ["type": "picture-elements", "title": "Ground floor", "image": "/local/a.png"],
                    ["type": "picture-elements", "image": "/local/b.png"],
                    ["type": "picture-elements", "camera_image": "camera.door"],
                ]]]]))
                : .failure(widgetStubUnexpected)
        }
        let query = WidgetPictureElementsCardAppEntityQuery()

        let collection = try await query.suggestedEntities()
        // Under the name of their server, which tells the cards of two homes apart.
        #expect(collection.sections.count == 1)
        let suggested = collection.items
        #expect(suggested.map(\.title) == ["Ground floor", "Plan (2)"])
        #expect(suggested.map(\.dashboardTitle) == ["Plan", "Plan"])
        let references = suggested.compactMap { WidgetPictureElementsCardReference(id: $0.id) }
        #expect(references.map(\.picture) == ["/local/a.png", "/local/b.png"])
        #expect(references.map(\.title) == ["Ground floor", nil])
        #expect(references.map(\.dashboardPath) == [dashboardPath, dashboardPath])
        #expect(!String(describing: suggested[0].displayRepresentation.title).isEmpty)
        // Only dashboards have cards to read.
        #expect(connection.sentCommands == ["lovelace/config"])
    }

    /// A widget that is already set up is named from what the app has stored, so it keeps its
    /// configuration while the server cannot be reached.
    @available(iOS 17, *)
    @Test func aPickedCardIsNamedWithoutTheServer() async throws {
        let connection = try install(panels: [("Plan", dashboardPath, AppPanel.lovelaceComponent)])
        let query = WidgetPictureElementsCardAppEntityQuery()

        let picked = try await query.entities(for: [
            reference().id,
            WidgetPictureElementsCardReference(
                serverId: Self.serverId,
                dashboardPath: dashboardPath,
                picture: "/local/b.png"
            ).id,
            WidgetPictureElementsCardReference(serverId: Self.serverId, dashboardPath: "gone", picture: "").id,
            "not a card",
        ])
        #expect(picked.map(\.title) == ["Ground floor", "Plan", "gone"])
        #expect(picked.map(\.dashboardTitle) == ["Plan", "Plan", "gone"])
        #expect(connection.sent.isEmpty)
    }

    /// A new widget shows the picture as it is, with the time of its states.
    @available(iOS 17, *)
    @Test func aNewWidgetHasNoCardAndShowsThePictureAsItIs() async throws {
        let intent = WidgetPictureElementsAppIntent()
        #expect(intent.card == nil)
        #expect(intent.showLastUpdateTime)
        #expect(intent.background == .picture)
        #expect(intent.rotation == .none)
        #expect(!intent.showNumberedButtons)
        // It only carries the configuration: there is nothing to do when it is run.
        _ = try await intent.perform()
        _ = WidgetPictureElementsAppIntent.parameterSummary
        _ = await WidgetPictureElements().body
    }

    // MARK: - Helpers

    private func removeStatesCache() {
        try? FileManager.default.removeItem(at: AppConstants.widgetCachedStates(
            widgetId: "picture-elements-\(reference().fileName)"
        ))
    }

    @discardableResult
    private func install(
        panels: [(title: String, path: String, component: String)] = [],
        _ respond: @escaping WidgetStubConnection.Responder = { _ in .failure(widgetStubUnexpected) }
    ) throws -> WidgetStubConnection {
        let database = try SettingsTestDatabase.make()
        try database.write { db in
            for panel in panels {
                try AppPanel(
                    serverId: Self.serverId,
                    title: panel.title,
                    path: panel.path,
                    component: panel.component,
                    showInSidebar: true
                ).insert(db)
            }
        }
        Current.database = { database }
        Current.magicItemProvider = { WidgetPreviewMagicItemProvider() }
        let servers = FakeServerManager()
        let server = servers.add(identifier: .init(rawValue: Self.serverId), serverInfo: .fake())
        Current.servers = servers
        let connection = WidgetStubConnection(respond: respond)
        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)
        return connection
    }
}
