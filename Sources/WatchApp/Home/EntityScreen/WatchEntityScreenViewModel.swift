import Foundation
import HAKit
import Shared
import UIKit
import WatchKit

/// Backs an entity's screen: keeps its state fresh over REST, turns it into what the screen shows
/// with `WatchEntityScreenBuilder`, and sends what the screen's controls ask for.
///
/// A control answers at once: the state it is expected to cause is shown until the server confirms
/// it, or for a few seconds when it doesn't.
final class WatchEntityScreenViewModel: ObservableObject {
    /// Nil until the first state arrives.
    @Published private(set) var screen: WatchEntityScreen?
    /// The entity's own name, once its state is read.
    @Published private(set) var name: String?
    /// The picture of a media player or a camera, once read.
    @Published private(set) var image: UIImage?

    let entityId: String
    let serverId: String

    private let poller: WatchEntityStatePoller
    private var entity: HAEntity?
    private var isStale = false
    private var isAlternate = false
    private var history: WatchEntityHistory?
    private var forecast: [WatchEntityForecast] = []
    /// The server's icons by device class, which reach the watch with its home dashboard.
    private var componentIcons: EntityComponentIconsMap?
    private var imagePath: String?
    /// What the last command is expected to cause, shown until the server has had time to say so.
    private var expected: (state: String?, attributes: [String: AnyHashable], until: Date)?
    private var pendingLevel: DispatchWorkItem?
    private var clock: Timer?

    /// How long an expected state is shown over what the server still reports.
    private static let expectationWindow: TimeInterval = 4
    /// How long the crown or a drag has to rest before its value is sent.
    private static let levelDelay: TimeInterval = 0.35
    /// The domains whose screens show the entity's last day.
    private static let historyDomains: Set<Domain> = [.sensor, .binarySensor, .person, .deviceTracker]

    init(entityId: String, serverId: String) {
        self.entityId = entityId
        self.serverId = serverId
        self.poller = WatchEntityStatePoller(entityId: entityId, serverId: serverId)
    }

    private var server: Server? {
        Current.servers.all.first { $0.identifier.rawValue == serverId }
    }

    private var domain: Domain? {
        entityId.split(separator: ".").first.flatMap { Domain(rawValue: String($0)) }
    }

    func start() {
        poller.start { [weak self] snapshot in
            guard let self else { return }
            if let fetched = snapshot.entity {
                entity = fetched
            }
            isStale = snapshot.isStale
            rebuild()
        }
        loadComponentIcons()
        guard let server else { return }
        if let domain, Self.historyDomains.contains(domain) {
            WatchEntityContentFetcher.fetchHistory(entityId: entityId, server: server) { [weak self] history in
                self?.history = history
                self?.rebuild()
            }
        }
        if domain == .weather {
            WatchEntityContentFetcher.fetchForecast(entityId: entityId, server: server) { [weak self] forecast in
                self?.forecast = forecast
                self?.rebuild()
            }
        }
        if domain == .timer {
            // A running timer counts down between two states.
            clock = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                self?.rebuild()
            }
        }
    }

    private func loadComponentIcons() {
        let serverId = serverId
        Task { [weak self] in
            // Reading what the phone sent takes a moment, so it stays off the main thread.
            let icons = await Task.detached(priority: .userInitiated) {
                WatchHomeDashboardStore.load(serverId: serverId)
                    .flatMap(DashboardCacheContents.init(data:))
                    .flatMap { WatchHomeDashboardIcons.icons(in: $0.responses) }
            }.value
            await MainActor.run {
                self?.componentIcons = icons
                self?.rebuild()
            }
        }
    }

    func stop() {
        poller.stop()
        clock?.invalidate()
        clock = nil
        pendingLevel?.cancel()
    }

    // MARK: - What the screen shows

    /// The entity as the screen shows it: what the server last said, with what the last command is
    /// expected to change laid over it.
    private var shownEntity: HAEntity? {
        guard let entity else { return nil }
        guard let expected, expected.until > Current.date() else { return entity }
        var attributes = entity.attributes.dictionary
        for (key, value) in expected.attributes {
            attributes[key] = value.base
        }
        return (try? HAEntity(
            entityId: entity.entityId,
            state: expected.state ?? entity.state,
            lastChanged: expected.state == nil ? entity.lastChanged : Current.date(),
            lastUpdated: entity.lastUpdated,
            attributes: attributes,
            context: entity.context
        )) ?? entity
    }

    private var builder: WatchEntityScreenBuilder? {
        shownEntity.map {
            WatchEntityScreenBuilder(
                entity: $0,
                serverId: serverId,
                history: history,
                isStale: isStale,
                isAlternate: isAlternate,
                forecast: forecast,
                componentIcons: componentIcons,
                canEditDates: WatchEntityBars.isAvailable
            )
        }
    }

    private func rebuild() {
        guard let builder else { return }
        let built = builder.screen()
        if built != screen {
            screen = built
        }
        if builder.name != name {
            name = builder.name
        }
        if case let .picture(picture) = built.content, picture.path != imagePath {
            imagePath = picture.path
            fetchImage()
        }
    }

    private func fetchImage() {
        guard let imagePath, let server else { return }
        WatchEntityContentFetcher.fetchImage(path: imagePath, server: server) { [weak self] image in
            guard let self, imagePath == self.imagePath else { return }
            self.image = image
        }
    }

    // MARK: - What the controls do

    /// Sends a command and shows what it is expected to cause.
    func send(_ command: WatchEntityCommand) {
        guard let server else { return }
        WKInterfaceDevice.current().play(.click)
        if command.expectedState != nil || !command.expectedAttributes.isEmpty {
            expected = (
                command.expectedState,
                command.expectedAttributes,
                Current.date().addingTimeInterval(Self.expectationWindow)
            )
            rebuild()
        }
        WatchServiceCallSender.send(
            domain: command.domain,
            service: command.service,
            payload: WatchServiceCallSender.payload(entityId: entityId, data: command.payload),
            server: server
        ) { [weak self] success in
            guard let self else { return }
            if !success {
                WKInterfaceDevice.current().play(.failure)
                expected = nil
                rebuild()
            }
            poller.refresh(after: 1)
        }
    }

    /// The value the crown shows and moves.
    var levelValue: Double {
        get { screen?.level?.value ?? 0 }
        set { setLevel(newValue) }
    }

    /// Shows a value the crown or a drag moved to, and sends it once the movement rests.
    func setLevel(_ value: Double) {
        guard let level = screen?.level, let builder else { return }
        let stepped = level.value(steppedBy: (value - level.value) / max(level.step, .leastNonzeroMagnitude))
        guard stepped != level.value else { return }
        let command = builder.command(for: level, value: stepped)
        expected = (
            command.expectedState,
            command.expectedAttributes,
            Current.date().addingTimeInterval(Self.expectationWindow)
        )
        rebuild()
        pendingLevel?.cancel()
        let work = DispatchWorkItem { [weak self] in
            self?.send(command)
        }
        pendingLevel = work
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.levelDelay, execute: work)
    }

    /// Switches what the screen moves: a blind's tilt, a thermostat's other temperature.
    func toggleAlternate() {
        isAlternate.toggle()
        rebuild()
    }

    func refreshPicture() {
        fetchImage()
    }
}
