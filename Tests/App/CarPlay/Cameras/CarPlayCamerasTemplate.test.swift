import CarPlay
import GRDB
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// The Cameras tab: a card per camera, in the order of the areas, that plays when it's selected.
@Suite(.sharedState)
@MainActor
struct CarPlayCamerasTemplateTests {
    /// Answers the requests for stills, in the order they came.
    private final class StillServer {
        private(set) var requested: [String] = []
        private var answers: [String: CheckedContinuation<UIImage, Error>] = [:]

        @MainActor
        func still(of entityId: String) async throws -> UIImage {
            requested.append(entityId)
            return try await withCheckedThrowingContinuation { answers[entityId] = $0 }
        }

        @MainActor
        func answer(_ entityId: String, with result: Result<UIImage, Error> = .success(StillServer.image)) {
            answers.removeValue(forKey: entityId)?.resume(with: result)
        }

        @MainActor
        func answerAll() {
            answers.keys.forEach { answer($0, with: .failure(URLError(.timedOut))) }
        }

        static let image = UIGraphicsImageRenderer(size: CGSize(width: 32, height: 18)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 32, height: 18))
        }
    }

    private let server: Server
    private let database: DatabaseQueue
    private let stills = StillServer()
    private let bridge = FakeCameraLiveBridge()
    private let player: CarPlayCameraPlayer
    private let presenter = FakeCarPlayAlertPresenter()
    private let cacheDirectory = FileManager.default.temporaryDirectory
        .appendingPathComponent("cameras-tab-\(UUID().uuidString)", isDirectory: true)

    init() throws {
        let servers = FakeServerManager()
        Current.servers = servers
        self.server = servers.addFake()
        let api = HomeAssistantAPI(server: server)
        api.connection = HAMockConnection()
        Current.cachedApis = [server.identifier: api]
        let database = try CarPlayTestDatabase.make()
        self.database = database
        Current.database = { database }
        self.player = CarPlayCameraPlayer(
            audioSession: CarPlayCameraAudioSession(activate: {}, deactivate: {}),
            makeBridge: { [bridge] _, _ in bridge }
        )
    }

    private func makeSut(isVideoSupported: Bool = true, isOpened: Bool = true) -> CarPlayCamerasTemplate {
        let viewModel = CarPlayCamerasViewModel(
            player: player,
            stills: CarPlayCameraStillLoader(
                cache: CarPlayCameraStillCache(directory: cacheDirectory),
                load: { [stills] in try await stills.still(of: $1) }
            ),
            isOpened: isOpened
        )
        let sut = CarPlayCamerasTemplate(viewModel: viewModel, isVideoSupported: { isVideoSupported })
        sut.alertPresenterOverride = presenter
        return sut
    }

    private func finish() {
        stills.answerAll()
        player.stop()
        try? FileManager.default.removeItem(at: cacheDirectory)
    }

    private func states(_ entities: [(id: String, name: String, state: String)]) throws -> HACachedStates {
        var dictionary: [String: HAEntity] = [:]
        for entity in entities {
            dictionary[entity.id] = try HAEntity(
                entityId: entity.id,
                state: entity.state,
                lastChanged: Date(),
                lastUpdated: Date(),
                attributes: ["friendly_name": entity.name],
                context: .init(id: "", userId: "", parentId: "")
            )
        }
        return HACachedStates(entitiesDictionary: dictionary)
    }

    private func show(_ entities: [(id: String, name: String, state: String)], in sut: CarPlayCamerasTemplate) throws {
        try sut.entitiesStateChange(serverId: server.identifier.rawValue, entities: states(entities))
    }

    private func save(area name: String, order: Int, entities: Set<String>) throws {
        try database.write { db in
            try AppArea(
                id: "\(server.identifier.rawValue)-\(name)", serverId: server.identifier.rawValue, areaId: name,
                name: name, aliases: [], picture: nil, icon: nil, sortOrder: order, entities: entities
            ).insert(db, onConflict: .replace)
        }
    }

    private func rows(_ sut: CarPlayCamerasTemplate) -> [CPListImageRowItem] {
        sut.template.sections.flatMap(\.items).compactMap { $0 as? CPListImageRowItem }
    }

    @available(iOS 26.4, *)
    private func cards(_ sut: CarPlayCamerasTemplate) -> [CPListImageRowItemCardElement] {
        rows(sut).flatMap(\.elements).compactMap { $0 as? CPListImageRowItemCardElement }
    }

    @Test func camerasFollowTheOrderOfTheAreas() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        try save(area: "Garden", order: 0, entities: ["camera.pond", "camera.gate"])
        try save(area: "Attic", order: 1, entities: ["camera.attic"])
        try await database.write { [server] db in
            var hidden = try EntityRegistryListForDisplay.Entity(data: .dictionary(["ei": "camera.hidden", "hb": true]))
            hidden.serverId = server.identifier.rawValue
            try hidden.insert(db)
        }
        let sut = makeSut()

        try show([
            ("camera.anywhere", "Anywhere", "idle"),
            ("camera.attic", "Attic", "unavailable"),
            ("camera.gate", "Gate", "idle"),
            ("camera.hidden", "Hidden", "idle"),
            ("camera.pond", "Pond", "idle"),
            ("light.kitchen", "Kitchen", "on"),
        ], in: sut)

        let isShown = await carPlayEventually { cards(sut).count == 4 }
        #expect(isShown)
        #expect(cards(sut).map(\.title) == ["Gate", "Pond", "Attic", "Anywhere"])
        #expect(cards(sut).map { $0.thumbnail?.imageOverlay?.text } == ["Garden", "Garden", "Attic", nil])
        #expect(cards(sut).map(\.isEnabled) == [true, true, false, true])
        #expect(cards(sut)[2].subtitle?.isEmpty == false, "an unavailable camera says so")
        #expect(cards(sut).allSatisfy { $0.playbackConfiguration?.preferredPresentation == .video })
        sut.update()
        sut.templateWillDisappear(template: sut.template)
    }

    /// CarPlay shows nothing of a list until it has received all of its images.
    @Test func onlyTheFirstRowStartsWithItsStills() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let cache = CarPlayCameraStillCache(directory: cacheDirectory)
        let entities = (1 ... 8).map { (id: "camera.\($0)", name: "\($0)", state: "idle") }
        let cameras = entities.map {
            CarPlayCamera(serverId: server.identifier.rawValue, entityId: $0.id, name: $0.name, isAvailable: true)
        }
        cameras.forEach { cache.store(UIImage(size: CGSize(width: 16, height: 9), color: .red), for: $0) }
        let isCached = await carPlayEventually { cache.stills(for: cameras).count == cameras.count }
        try #require(isCached)
        let sut = makeSut()
        try show(entities, in: sut)
        let isShown = await carPlayEventually { cards(sut).count == cameras.count }
        try #require(isShown)
        let firstRow = rows(sut)[0].elements
        let secondRow = rows(sut)[1].elements

        // Nothing new was loaded: the second row gets the still it had.
        let isFilled = await carPlayEventually { rows(sut)[1].elements[0] !== secondRow[0] }
        #expect(isFilled)
        #expect(stills.requested.count == 3)
        #expect(rows(sut)[0].elements[0] === firstRow[0])
    }

    /// Every still makes CarPlay receive its whole row again.
    @Test func stillsThatReplaceOthersAreDrawnTogether() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let cache = CarPlayCameraStillCache(directory: cacheDirectory)
        let cameras = ["camera.a", "camera.b"].map {
            CarPlayCamera(serverId: server.identifier.rawValue, entityId: $0, name: $0, isAvailable: true)
        }
        cameras.forEach { cache.store(UIImage(size: CGSize(width: 16, height: 9), color: .red), for: $0) }
        let isCached = await carPlayEventually { cache.stills(for: cameras).count == 2 }
        try #require(isCached)
        let sut = makeSut()
        try show([("camera.a", "A", "idle"), ("camera.b", "B", "idle")], in: sut)
        let isShown = await carPlayEventually { cards(sut).count == 2 && stills.requested.count == 2 }
        try #require(isShown)
        let before = cards(sut)

        stills.answer("camera.a")
        try await Task.sleep(for: .seconds(1))
        #expect(cards(sut)[0] === before[0], "the first of them doesn't redraw the row by itself")
        stills.answer("camera.b")
        let isRedrawn = await carPlayEventually { cards(sut)[0] !== before[0] }
        #expect(isRedrawn)
        let after = cards(sut)
        try await Task.sleep(for: .seconds(1))
        #expect(cards(sut)[0] === after[0])
    }

    /// Its stills would hold up the tab that is on screen.
    @Test func aTabNobodyOpenedLoadsNothing() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut(isOpened: false)
        try show([("camera.a", "A", "idle")], in: sut)
        await Task.yield()
        #expect(rows(sut).isEmpty)
        #expect(stills.requested.isEmpty)

        sut.templateWillAppear(template: sut.template)
        let isShown = await carPlayEventually { cards(sut).map(\.title) == ["A"] }
        #expect(isShown)
        let hasAsked = await carPlayEventually { stills.requested == ["camera.a"] }
        #expect(hasAsked)
    }

    @Test func aTabWithoutCamerasSaysSoWhenItIsOpened() throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut(isOpened: false)
        try show([("light.kitchen", "Kitchen", "on")], in: sut)
        #expect(sut.template.emptyViewSubtitleVariants == [L10n.CarPlay.State.Loading.title])

        sut.templateWillAppear(template: sut.template)
        #expect(sut.template.emptyViewSubtitleVariants == [L10n.CameraList.Empty.message])
    }

    @Test func aBrokenDatabaseOnlyCostsTheOrder() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let broken = try CarPlayTestDatabase.broken()
        Current.database = { broken }
        let sut = makeSut()

        try show([("camera.b", "B", "idle"), ("camera.a", "A", "idle")], in: sut)

        let isShown = await carPlayEventually { cards(sut).map(\.title) == ["A", "B"] }
        #expect(isShown)
    }

    /// First cards first, and one that fails doesn't keep the others from being asked for.
    @Test func stillsAreLoadedInTheOrderOfTheCardsAndKept() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut()
        let entities = (1 ... 8).map { (id: "camera.\($0)", name: "\($0)", state: "idle") }
        try show(entities, in: sut)

        let hasAsked = await carPlayEventually { stills.requested.count == 3 }
        #expect(hasAsked)
        #expect(stills.requested.sorted() == ["camera.1", "camera.2", "camera.3"])
        let isShown = await carPlayEventually { cards(sut).count == 8 }
        try #require(isShown)
        let row = rows(sut)[0]
        let otherRow = rows(sut)[1]
        let before = row.elements
        let otherBefore = otherRow.elements

        stills.answer("camera.1")
        stills.answer("camera.2")
        stills.answer("camera.3", with: .failure(URLError(.badServerResponse)))

        let goesOn = await carPlayEventually { stills.requested.count == 6 }
        #expect(goesOn)
        let isRedrawn = await carPlayEventually { row.elements[0] !== before[0] }
        #expect(isRedrawn)
        #expect(rows(sut)[0] === row, "the list itself is left alone, or a tap in progress is lost")
        #expect(otherRow.elements[0] === otherBefore[0], "a row without new stills is left alone")

        // The same cameras again ask for nothing new, and the next launch starts with the stills.
        try show(entities, in: sut)
        let cache = CarPlayCameraStillCache(directory: cacheDirectory)
        let camera = CarPlayCamera(
            serverId: server.identifier.rawValue, entityId: "camera.1", name: "1", isAvailable: true
        )
        let isCached = await carPlayEventually { !cache.stills(for: [camera]).isEmpty }
        #expect(isCached)
    }

    @Test func returningToTheListPicksUpNewAreasAndStopsTheCamera() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut()
        sut.templateWillAppear(template: sut.template)
        try show([("camera.a", "A", "idle"), ("camera.b", "B", "idle")], in: sut)
        let isShown = await carPlayEventually { cards(sut).map(\.title) == ["A", "B"] }
        try #require(isShown)
        CarPlayTestRows.tapImageRow(rows(sut)[0], index: 0)
        let isPlaying = await carPlayEventually { player.isActive }
        #expect(isPlaying)

        try save(area: "Garden", order: 0, entities: ["camera.b"])
        sut.templateWillAppear(template: CPListTemplate(title: nil, sections: []))
        #expect(player.isActive, "another tab appearing says nothing about this one")
        sut.templateWillAppear(template: sut.template)

        #expect(!player.isActive)
        let isRearranged = await carPlayEventually { cards(sut).map(\.title) == ["B", "A"] }
        #expect(isRearranged)
    }

    @Test func aCameraThatCannotBePlayedSaysSo() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut()
        try show([("camera.a", "A", "idle")], in: sut)
        let isShown = await carPlayEventually { cards(sut).count == 1 }
        try #require(isShown)
        var completions = 0
        let row = rows(sut)[0]
        row.listImageRowHandler?(row, 7) { completions += 1 }
        #expect(completions == 1)

        Current.servers.remove(identifier: server.identifier)
        row.listImageRowHandler?(row, 0) { completions += 1 }

        let isTold = await carPlayEventually { presenter.presentedTemplate != nil }
        #expect(isTold)
        #expect(completions == 2)
        presenter.presentedTemplate = nil
        player.onFailure?(.timedOut)
        #expect(presenter.presentedTemplates.count == 2)
    }

    /// The second of two quick taps wins, and the first says nothing.
    @Test func anotherTapReplacesTheFirst() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut()
        try show([("camera.a", "A", "idle"), ("camera.b", "B", "idle")], in: sut)
        let isShown = await carPlayEventually { cards(sut).count == 2 }
        try #require(isShown)
        var completions = 0
        let row = rows(sut)[0]

        row.listImageRowHandler?(row, 0) { completions += 1 }
        row.listImageRowHandler?(row, 1) { completions += 1 }

        let isDone = await carPlayEventually { completions == 2 && player.isActive }
        #expect(isDone)
        #expect(presenter.presentedTemplates.isEmpty)
        sut.stopPlayback()
        #expect(!player.isActive)
    }

    /// A camera that is still starting would open over whatever the driver went on to.
    @Test func returningToTheListForgetsACameraThatIsStarting() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut()
        try show([("camera.a", "A", "idle")], in: sut)
        let isShown = await carPlayEventually { cards(sut).count == 1 }
        try #require(isShown)
        bridge.whileStarting = { await MainActor.run { sut.templateWillAppear(template: sut.template) } }
        var isDone = false
        let row = rows(sut)[0]

        row.listImageRowHandler?(row, 0) { isDone = true }

        let isForgotten = await carPlayEventually { isDone }
        #expect(isForgotten)
        #expect(!player.isActive)
        #expect(player.player == nil)
        #expect(presenter.presentedTemplates.isEmpty)
    }

    /// The other server may never answer, and must not leave these cameras under its name.
    @Test func selectingAnotherServerTakesTheCamerasAway() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut()
        try show([("camera.a", "A", "idle")], in: sut)
        let isShown = await carPlayEventually { cards(sut).count == 1 }
        try #require(isShown)

        sut.selectServer(id: server.identifier.rawValue)
        sut.selectServer(id: "other")

        let isEmpty = await carPlayEventually { cards(sut).isEmpty }
        #expect(isEmpty)
        #expect(sut.template.emptyViewSubtitleVariants == [L10n.CarPlay.State.Loading.title])
    }

    /// Many cars can't show video, which has to be said instead of opening an empty Now Playing.
    @Test func aCarWithoutVideoIsToldSo() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut(isVideoSupported: false)
        try show([("camera.a", "A", "idle")], in: sut)
        let isShown = await carPlayEventually { cards(sut).count == 1 }
        try #require(isShown)
        #expect(cards(sut)[0].playbackConfiguration == nil)

        CarPlayTestRows.tapImageRow(rows(sut)[0], index: 0)

        let alert = try #require(presenter.presentedTemplate as? CPAlertTemplate)
        #expect(alert.titleVariants.first == L10n.CarPlay.Cameras.VideoNotSupported.title)
        #expect(!player.isActive)
    }

    /// There is no car here, so no video either.
    @Test func theAppsTabAsksTheCarAboutVideo() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        #expect(!CarPlayVideoSupport().isSupported)
        let sut = CarPlayCamerasTemplate.build(isOpened: true)
        #expect(sut.alertPresenter == nil)
        try show([("camera.a", "A", "unavailable")], in: sut)
        let isShown = await carPlayEventually { cards(sut).count == 1 }
        #expect(isShown)
        #expect(cards(sut).first?.playbackConfiguration == nil)
    }

    /// Each still makes the camera produce an image, so they aren't asked for on every visit.
    @Test func stillsAreRefreshedAfterAWhile() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let sut = makeSut()
        try show([("camera.a", "A", "idle")], in: sut)
        let hasAsked = await carPlayEventually { stills.requested.count == 1 }
        try #require(hasAsked)
        let isShown = await carPlayEventually { cards(sut).count == 1 }
        try #require(isShown)
        let before = cards(sut)[0]
        stills.answer("camera.a")
        let isLoaded = await carPlayEventually { cards(sut)[0] !== before }
        try #require(isLoaded)

        sut.templateWillAppear(template: sut.template)
        #expect(stills.requested.count == 1)

        Current.date = { Date().addingTimeInterval(6 * 60) }
        sut.templateWillAppear(template: sut.template)
        let hasAskedAgain = await carPlayEventually { stills.requested.count == 2 }
        #expect(hasAskedAgain)
    }

    @Test func theAppsStillsComeFromTheServersCameraProxy() async throws {
        guard #available(iOS 26.4, *) else { return }
        defer { finish() }
        let listener = try CountingHTTPListener()
        defer { listener.stop() }
        let port = await listener.waitForPort()
        let address = try URL(string: "http://127.0.0.1:\(#require(port))")
        server.update { $0.connection.set(address: address, for: .external) }
        let viewModel = CarPlayCamerasViewModel(
            player: player,
            stills: CarPlayCameraStillLoader(cache: CarPlayCameraStillCache(directory: cacheDirectory))
        )

        try viewModel.update(serverId: server.identifier.rawValue, entities: states([("camera.a", "A", "idle")]))

        let hasAsked = await LoadTolerantDeadline.waitUntil {
            listener.requestLines.contains { $0.contains("/api/camera_proxy/camera.a") }
        }
        #expect(hasAsked)
    }
}
