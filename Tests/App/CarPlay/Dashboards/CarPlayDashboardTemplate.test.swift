import CarPlay
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// A dashboard page in the car: what it lists, and what selecting each thing does.
///
/// `.sharedState`: installs a server in `Current`.
@Suite(.sharedState)
@MainActor
struct CarPlayDashboardTemplateTests {
    private final class Fixture {
        let stub = NativeHomeServerStub()
        let navigator = FakeCarPlayNavigator()
        let bridge = FakeCameraLiveBridge()
        var isVideoSupported = true
        var stills: [String] = []
        let cacheDirectory = FileManager.default.temporaryDirectory
            .appendingPathComponent("dashboards-\(UUID().uuidString)", isDirectory: true)

        @MainActor
        lazy var session = CarPlayDashboardSession(
            server: stub.server,
            cameras: CarPlayDashboardCameras(
                stills: CarPlayCameraStillLoader(
                    cache: CarPlayCameraStillCache(directory: cacheDirectory),
                    load: { [weak self] _, entityId in
                        self?.stills.append(entityId)
                        return UIImage(size: CGSize(width: 16, height: 9), color: .red)
                    }
                ),
                player: CarPlayCameraPlayer(
                    audioSession: CarPlayCameraAudioSession(activate: {}, deactivate: {}),
                    makeBridge: { [bridge] _, _ in bridge }
                ),
                isVideoSupported: { [weak self] in self?.isVideoSupported ?? false }
            )
        )
    }

    private static let states: [String: [String: Any]] = [
        "light.kitchen": state("on", "Light"),
        "lock.door": state("locked", "Door"),
        "climate.home": state("heat", "Heating"),
        "camera.door": state("idle", "Porch"),
        "sensor.temperature": state("21", "Temperature"),
    ]

    private static func state(_ state: String, _ name: String) -> [String: Any] {
        ["s": state, "a": ["friendly_name": name], "c": "c", "lc": 1_700_000_000.0]
    }

    private static let cards: [[String: Any]] = [
        ["type": "tile", "entity": "light.kitchen"],
        ["type": "tile", "entity": "lock.door"],
        ["type": "tile", "entity": "climate.home"],
        ["type": "tile", "entity": "sensor.temperature"],
        [
            "type": "tile",
            "entity": "light.kitchen",
            "name": "Next",
            "tap_action": ["action": "navigate", "navigation_path": "second"],
        ],
        [
            "type": "tile",
            "entity": "light.kitchen",
            "name": "Script",
            "tap_action": ["action": "perform-action", "perform_action": "script.leave",
                           "confirmation": ["text": "Leaving?"]],
        ],
        [
            "type": "tile",
            "entity": "light.kitchen",
            "name": "Ask first",
            "tap_action": ["action": "toggle", "confirmation": ["exemptions": [["user": "user-1"]]]],
        ],
        [
            "type": "tile", "entity": "lock.door", "name": "Ask once",
            "tap_action": ["action": "toggle", "confirmation": ["text": "Open up?"]],
        ],
        ["type": "tile", "entity": "camera.door"],
    ]

    @available(iOS 26.0, *)
    private func withPage(
        _ body: (Fixture, CarPlayDashboardTemplate) async throws -> Void
    ) async throws {
        let fixture = Fixture()
        fixture.stub.dashboards["rooms"] = HAData(value: ["title": "Rooms", "views": [
            ["title": "Main", "path": "main", "icon": "mdi:home", "cards": Self.cards],
            ["path": "second", "cards": [["type": "tile", "entity": "sensor.temperature"]]],
        ]])
        let tab = CarPlayDashboardTab(serverId: fixture.stub.server.identifier.rawValue, path: "rooms")
        let sut = CarPlayDashboardTemplate(tab: tab, session: fixture.session)
        sut.navigatorOverride = fixture.navigator
        defer {
            fixture.session.stop()
            NativeHomeCache.remove(serverId: fixture.stub.server.identifier.rawValue)
            try? FileManager.default.removeItem(at: fixture.cacheDirectory)
        }
        #expect(sut.template.emptyViewSubtitleVariants == [L10n.CarPlay.State.Loading.title])
        fixture.session.start()
        let isFollowing = await carPlayEventually {
            fixture.stub.connection.subscribedCommands.contains("subscribe_entities")
        }
        try #require(isFollowing)
        fixture.stub.sendStates(Self.states)
        let isShown = await carPlayEventually { titles(sut).count == Self.cards.count }
        try #require(isShown)
        try await body(fixture, sut)
    }

    @available(iOS 26.0, *)
    private func rows(_ sut: CarPlayDashboardTemplate) -> [CPListImageRowItem] {
        sut.template.sections.flatMap(\.items).compactMap { $0 as? CPListImageRowItem }
    }

    @available(iOS 26.0, *)
    private func tiles(_ sut: CarPlayDashboardTemplate) -> [CPListImageRowItemCondensedElement] {
        rows(sut).flatMap(\.elements).compactMap { $0 as? CPListImageRowItemCondensedElement }
    }

    @available(iOS 26.0, *)
    private func titles(_ sut: CarPlayDashboardTemplate) -> [String] {
        rows(sut).flatMap(\.elements).compactMap { element in
            if let tile = element as? CPListImageRowItemCondensedElement {
                return tile.title
            }
            guard #available(iOS 26.4, *) else { return nil }
            return (element as? CPListImageRowItemCardElement)?.title
        }
    }

    @available(iOS 26.0, *)
    private func tap(_ title: String, in sut: CarPlayDashboardTemplate) async -> Bool {
        guard let index = tiles(sut).firstIndex(where: { $0.title == title }), let row = rows(sut).first else {
            return false
        }
        return await withCheckedContinuation { continuation in
            row.listImageRowHandler?(row, index) { continuation.resume(returning: true) }
        }
    }

    private func calls(_ fixture: Fixture) -> [String] {
        fixture.stub.connection.sent.filter { $0.type.command == "call_service" }.compactMap { request in
            [request.data["domain"], request.data["service"]].compactMap { $0 as? String }.joined(separator: ".")
        }
    }

    @available(iOS 26.0, *)
    @Test func thePageListsTheDashboardAndItsViews() async throws {
        try await withPage { _, sut in
            #expect(sut.template.tabTitle == "rooms")
            #expect(titles(sut) == [
                "Light", "Door", "Heating", "Temperature", "Next", "Script", "Ask first", "Ask once", "Porch",
            ])
            // The tiles are one row, and the camera a card in another.
            #expect(rows(sut).count == 2)
            #expect(sut.template.headerGridButtons?.map(\.titleVariants.first) == ["Main", "second"])
            #expect(tiles(sut).first { $0.title == "Temperature" }?.imageShape == .roundedRectangle)
            #expect(tiles(sut).first { $0.title == "Light" }?.imageShape == .circular)
            #expect(tiles(sut).first { $0.title == "Heating" }?.accessorySymbolName == "chevron.forward")
        }
    }

    @available(iOS 26.0, *)
    @Test func anotherViewIsShownInPlace() async throws {
        try await withPage { fixture, sut in
            let second = fixture.session.views(of: .dashboard(urlPath: "rooms", viewPath: nil)).last
            let handler = try sut.showHandler(for: #require(second))
            try handler(#require(sut.template.headerGridButtons?.last))
            #expect(titles(sut) == ["Temperature"])
            #expect(fixture.navigator.pushedTemplates.isEmpty)
        }
    }

    @available(iOS 26.0, *)
    @Test func onlyWhatChangedIsDrawnAgain() async throws {
        try await withPage { fixture, sut in
            let section = sut.template.sections.first
            let light = tiles(sut)[0]
            let door = tiles(sut)[1]
            var states = Self.states
            states["light.kitchen"] = Self.state("off", "Light")
            fixture.stub.sendStates(states)

            // A change to the element itself is not always shown.
            let isRedrawn = await carPlayEventually { tiles(sut)[0] !== light }
            #expect(isRedrawn)
            #expect(tiles(sut)[0].subtitle != light.subtitle)
            #expect(tiles(sut)[1] === door)
            #expect(sut.template.sections.first === section)
        }
    }

    @available(iOS 26.0, *)
    @Test func aHiddenPageIsDrawnWhenItReappears() async throws {
        try await withPage { fixture, sut in
            sut.templateWillDisappear(template: sut.template)
            let light = tiles(sut)[0]
            var states = Self.states
            states["light.kitchen"] = Self.state("off", "Light")
            fixture.stub.sendStates(states)
            let hasArrived = await carPlayEventually { fixture.session.context.states.state("light.kitchen") == "off" }
            #expect(hasArrived)
            sut.update()
            #expect(tiles(sut)[0] === light)

            sut.templateWillAppear(template: sut.template)
            #expect(tiles(sut)[0] !== light)
        }
    }

    @available(iOS 26.0, *)
    @Test func aLightIsToggled() async throws {
        try await withPage { fixture, sut in
            fixture.stub.connection.heldCommands = ["call_service"]
            let isHandled = await tap("Light", in: sut)
            #expect(isHandled)
            let isSent = await carPlayEventually { calls(fixture) == ["light.turn_off"] }
            #expect(isSent)
            // A second tap while it is being carried out does nothing.
            _ = await tap("Light", in: sut)
            fixture.stub.connection.releaseAnswers()

            // Something that only tells its state does nothing.
            _ = await tap("Temperature", in: sut)
            #expect(calls(fixture) == ["light.turn_off"])
        }
    }

    /// The driver has to see that the tap was taken, however long the action takes.
    @available(iOS 26.0, *)
    @Test func anItemSaysAtOnceThatItsActionIsCarriedOut() async throws {
        try await withPage { fixture, sut in
            let state = tiles(sut)[0].subtitle
            fixture.stub.connection.heldCommands = ["call_service"]
            _ = await tap("Light", in: sut)
            #expect(tiles(sut)[0].subtitle == CarPlayEntityListItem.executingSubtitle)

            let isSent = await carPlayEventually { calls(fixture) == ["light.turn_off"] }
            #expect(isSent)
            fixture.stub.connection.releaseAnswers()
            let isDone = await carPlayEventually { tiles(sut)[0].subtitle == state }
            #expect(isDone)
        }
    }

    @available(iOS 26.0, *)
    @Test func aFailedActionIsTold() async throws {
        try await withPage { fixture, sut in
            fixture.stub.failing = ["call_service"]
            _ = await tap("Light", in: sut)
            let isTold = await carPlayEventually { fixture.navigator.presentedTemplate is CPAlertTemplate }
            #expect(isTold)
        }
    }

    @available(iOS 26.0, *)
    @Test func aLockAsksFirst() async throws {
        try await withPage { fixture, sut in
            _ = await tap("Door", in: sut)
            #expect(calls(fixture).isEmpty)
            CarPlayTestRows.run(CarPlayTestRows.action(
                fixture.navigator.presentedTemplate,
                L10n.Alerts.Confirm.confirm
            ))
            let isSent = await carPlayEventually { calls(fixture) == ["lock.unlock"] }
            #expect(isSent)
        }
    }

    @available(iOS 26.0, *)
    @Test func anActionAsksWhatItsCardSays() async throws {
        try await withPage { fixture, sut in
            _ = await tap("Script", in: sut)
            let question = try #require(fixture.navigator.presentedTemplate as? CPAlertTemplate)
            #expect(question.titleVariants == ["Leaving?"])
            CarPlayTestRows.run(CarPlayTestRows.action(question, L10n.Alerts.Confirm.confirm))
            let isSent = await carPlayEventually { calls(fixture) == ["script.leave"] }
            #expect(isSent)

            // This user is one of those the card doesn't ask.
            _ = await tap("Ask first", in: sut)
            let isToggled = await carPlayEventually { calls(fixture) == ["script.leave", "light.turn_off"] }
            #expect(isToggled)
        }
    }

    @available(iOS 26.0, *)
    @Test func anotherPageOpensAtOnceAndIsFilledOnceItIsOpen() async throws {
        try await withPage { fixture, sut in
            fixture.navigator.defersPushCompletion = true
            _ = await tap("Next", in: sut)
            let page = try #require(fixture.navigator.pushedTemplates.first as? CPListTemplate)
            #expect(page.sections.isEmpty)
            #expect(page.emptyViewSubtitleVariants == [L10n.CarPlay.State.Loading.title])

            fixture.navigator.finishPendingPushes()
            #expect(page.sections.count == 1)

            // HomeView doesn't say when a page comes back, so one that is covered is kept up to date.
            let light = tiles(sut)[0]
            var states = Self.states
            states["light.kitchen"] = Self.state("off", "Light")
            fixture.stub.sendStates(states)
            let isRedrawn = await carPlayEventually { tiles(sut)[0] !== light }
            #expect(isRedrawn)
        }
    }

    @available(iOS 26.0, *)
    @Test func aStateChangeOnAnOpenedPageIsDrawn() async throws {
        try await withPage { fixture, sut in
            _ = await tap("Next", in: sut)
            let page = try #require(fixture.navigator.pushedTemplates.first as? CPListTemplate)
            let row = try #require(page.sections.first?.items.first as? CPListImageRowItem)
            let sensor = row.elements[0]
            var states = Self.states
            states["sensor.temperature"] = Self.state("25", "Temperature")
            fixture.stub.sendStates(states)
            let isRedrawn = await carPlayEventually { row.elements[0] !== sensor }
            #expect(isRedrawn)
        }
    }

    @available(iOS 26.0, *)
    @Test func aTabIsDrawnOnceItIsOpened() async throws {
        try await withPage { fixture, _ in
            let tab = CarPlayDashboardTab(serverId: fixture.stub.server.identifier.rawValue, path: "rooms")
            let sut = CarPlayDashboardTemplate(tab: tab, session: fixture.session, isOpened: false)
            sut.update()
            #expect(sut.template.sections.isEmpty)
            sut.templateWillAppear(template: sut.template)
            #expect(titles(sut).count == Self.cards.count)
        }
    }

    @available(iOS 26.0, *)
    @Test func aThermostatOpensItsControls() async throws {
        try await withPage { fixture, sut in
            _ = await tap("Heating", in: sut)
            #expect(fixture.navigator.pushedTemplates.count == 1)
            // Its states come from the dashboard's own server, whichever the scene follows.
            sut.entitiesStateChange(serverId: "another", entities: HACachedStates(entitiesDictionary: [:]))
            var states = Self.states
            states["climate.home"] = Self.state("off", "Heating")
            fixture.stub.sendStates(states)
            let hasArrived = await carPlayEventually { fixture.session.context.states.state("climate.home") == "off" }
            #expect(hasArrived)
        }
    }

    @available(iOS 26.4, *)
    @Test func aCameraShowsAStillAndPlays() async throws {
        try await withPage { fixture, sut in
            let row = try #require(rows(sut).last)
            let card = { row.elements.first as? CPListImageRowItemCardElement }
            let first = try #require(card())
            #expect(first.playbackConfiguration != nil)
            let hasStill = await carPlayEventually { card() !== first }
            #expect(hasStill)
            #expect(fixture.stills == ["camera.door"])

            await withCheckedContinuation { continuation in
                row.listImageRowHandler?(row, 0) { continuation.resume() }
            }
            #expect(fixture.navigator.presentedTemplates.isEmpty)
            sut.templateWillAppear(template: sut.template)
            #expect(fixture.bridge.stopCount > 0)

            // Back on the list before it had started, it doesn't open, nor say that it failed.
            fixture.bridge.whileStarting = { @MainActor in fixture.session.cameras.stopPlayback() }
            await withCheckedContinuation { continuation in
                row.listImageRowHandler?(row, 0) { continuation.resume() }
            }
            #expect(fixture.navigator.presentedTemplates.isEmpty)

            fixture.isVideoSupported = false
            var completions = 0
            row.listImageRowHandler?(row, 0) { completions += 1 }
            #expect(completions == 1)
            #expect(fixture.navigator.presentedTemplate is CPAlertTemplate)
        }
    }

    @available(iOS 26.4, *)
    @Test func aCameraThatCannotBePlayedSaysSo() async throws {
        try await withPage { fixture, sut in
            let row = try #require(rows(sut).last)
            fixture.stub.servers.remove(identifier: fixture.stub.server.identifier)
            await withCheckedContinuation { continuation in
                row.listImageRowHandler?(row, 0) { continuation.resume() }
            }
            let isTold = await carPlayEventually { fixture.navigator.presentedTemplate is CPAlertTemplate }
            #expect(isTold)
        }
    }

    @available(iOS 26.0, *)
    @Test func aDashboardThatCannotBeShownSaysSo() async throws {
        try await withPage { fixture, _ in
            let sut = CarPlayDashboardTemplate(
                page: .dashboard(urlPath: "strategic", viewPath: nil),
                title: nil,
                session: fixture.session,
                isPushed: false
            )
            let isTold = await carPlayEventually {
                sut.template.emptyViewSubtitleVariants == [L10n.CarPlay.Dashboard.NotSupported.title]
            }
            #expect(isTold)
        }
    }

    @available(iOS 26.0, *)
    @Test func aLockWhoseCardAsksIsNotAskedAboutTwice() async throws {
        try await withPage { fixture, sut in
            _ = await tap("Ask once", in: sut)
            let question = try #require(fixture.navigator.presentedTemplate as? CPAlertTemplate)
            #expect(question.titleVariants == ["Open up?"])
            CarPlayTestRows.run(CarPlayTestRows.action(question, L10n.Alerts.Confirm.confirm))
            let isSent = await carPlayEventually { calls(fixture) == ["lock.unlock"] }
            #expect(isSent)
            #expect(fixture.navigator.presentedTemplates.count == 1)
        }
    }

    @available(iOS 26.0, *)
    @Test func viewsWithoutAButtonAreListedUnderThePage() async throws {
        try await withPage { fixture, _ in
            let sut = CarPlayDashboardTemplate(
                page: .dashboard(urlPath: "rooms", viewPath: nil),
                title: nil,
                session: fixture.session,
                isPushed: false,
                maximumViewButtons: 0
            )
            #expect(sut.template.headerGridButtons?.isEmpty != false)
            let views = try #require(sut.template.sections.last?.items.first as? CPListImageRowItem)
            #expect(views.elements.compactMap { ($0 as? CPListImageRowItemCondensedElement)?.title } == ["second"])

            views.listImageRowHandler?(views, 0) {}
            #expect(titles(sut) == ["Temperature", "Main"])
        }
    }

    @available(iOS 26.4, *)
    @Test func aStillThatArrivedWhileThePageWasHiddenIsShownWhenItIsBack() async throws {
        try await withPage { fixture, sut in
            let row = try #require(rows(sut).last)
            let hasLoaded = await carPlayEventually { fixture.stills == ["camera.door"] }
            #expect(hasLoaded)
            try await Task.sleep(for: .milliseconds(500))
            sut.templateWillDisappear(template: sut.template)
            let card = row.elements.first
            fixture.session.cameras.stillChanges.send(["camera.door"])
            #expect(row.elements.first === card)

            sut.templateWillAppear(template: sut.template)
            #expect(row.elements.first !== card)
        }
    }
}
