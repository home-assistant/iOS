import CryptoKit
import Foundation
import HAKit
import Shared

/// Reads cards and pictures from the server, and keeps the last good copy of both: a tap reloads the
/// widget, which should not download everything again, and a widget away from home still has to draw.
struct WidgetPictureElementsStore {
    private static let layoutValidity: TimeInterval = 15 * 60
    private static let pictureValidity: TimeInterval = 24 * 60 * 60
    private static let requestTimeout: TimeInterval = 8
    private static let mediaSourcePrefix = "media-source://"

    var directory: URL = AppConstants.widgetsCacheURL.appendingPathComponent("picture-elements", isDirectory: true)
    var connection: (Server) -> HAConnection? = { Current.api(for: $0)?.connection }
    var download: (Server, URL) async throws -> Data = Self.download

    // MARK: Cards

    /// Every picture elements card of a dashboard, in the order they have in the configuration.
    func cards(server: Server, dashboardPath: String) async throws -> [HADashboardPictureElementsCard] {
        guard let connection = connection(server) else {
            throw ServerConnectionError.noActiveURL(server.info.name)
        }
        // The default dashboard is addressed by a null path, the way the frontend addresses it.
        let urlPath: Any = dashboardPath == AppPanel.defaultDashboardPath ? NSNull() : dashboardPath
        let answer = try await connection.send(
            HARequest(type: .webSocket("lovelace/config"), data: ["url_path": urlPath, "force": false]),
            timeout: Self.requestTimeout
        )
        guard case let .dictionary(dashboard) = answer else {
            throw HAError.internal(debugDescription: "lovelace/config did not answer with a dashboard")
        }
        return WidgetPictureElementsCardFinder.cards(in: HADashboardValue(any: dashboard))
    }

    func layout(server: Server, card: WidgetPictureElementsCardReference) async -> WidgetPictureElementsCardLookup {
        let file = file(for: "layout-\(card.id)")
        if let layout = layout(in: file, maximumAge: Self.layoutValidity) {
            return .found(layout)
        }
        do {
            let cards = try await cards(server: server, dashboardPath: card.dashboardPath)
            guard let found = card.card(in: cards) else {
                // The server has answered, so this is not a failure to get over with the last copy.
                // The copy goes too: a widget away from home must not bring the card back.
                try? FileManager.default.removeItem(at: file)
                return .gone
            }
            if let layout = WidgetPictureElementsLayout(card: found) {
                try write(JSONEncoder().encode(layout), to: file)
                return .found(layout)
            }
        } catch {
            Current.Log.error("Picture elements widget failed to read its card: \(error.localizedDescription)")
        }
        return layout(in: file).map { .found($0) } ?? .unavailable
    }

    private func layout(in file: URL, maximumAge: TimeInterval = .infinity) -> WidgetPictureElementsLayout? {
        data(in: file, maximumAge: maximumAge)
            .flatMap { try? JSONDecoder().decode(WidgetPictureElementsLayout.self, from: $0) }
    }

    // MARK: Pictures

    func picture(server: Server, path: String) async -> Data? {
        let file = file(for: "picture-\(server.identifier.rawValue)-\(path)")
        if let data = data(in: file, maximumAge: Self.pictureValidity) {
            return data
        }
        do {
            guard let url = try await address(server: server, path: path) else { return nil }
            let data = try await download(server, url)
            // A sign-in page or half a file must not take the place of a good copy.
            guard WidgetPictureElementsRenderer.pixelSize(of: data) != nil else {
                throw HAError.internal(debugDescription: "\(path) did not answer with a picture")
            }
            write(data, to: file)
            // Read back from the file, which unlike the download does not count as the widget's memory.
            return self.data(in: file) ?? data
        } catch {
            Current.Log.error("Picture elements widget failed to download a picture: \(error.localizedDescription)")
            return data(in: file)
        }
    }

    /// A picture uploaded to the server is named by its media id, which the server gives an address for.
    private func address(server: Server, path: String) async throws -> URL? {
        guard path.hasPrefix(Self.mediaSourcePrefix) else { return URL(string: path) }
        guard let connection = connection(server) else {
            throw ServerConnectionError.noActiveURL(server.info.name)
        }
        let answer = try await connection.send(
            HARequest(type: .webSocket("media_source/resolve_media"), data: ["media_content_id": path]),
            timeout: Self.requestTimeout
        )
        guard case let .dictionary(media) = answer, let address = media["url"] as? String else {
            throw HAError.internal(debugDescription: "media_source/resolve_media did not answer with an address")
        }
        return URL(string: address)
    }

    /// A picture on another host must never be sent the server's token.
    static func needsAuthentication(_ url: URL) -> Bool {
        url.host == nil
    }

    private static func download(server: Server, url: URL) async throws -> Data {
        guard let api = Current.api(for: server) else {
            throw ServerConnectionError.noActiveURL(server.info.name)
        }
        let file = try await api.DownloadDataAt(url: url, needsAuth: needsAuthentication(url))
            .asyncValue(timeout: requestTimeout)
        defer { try? FileManager.default.removeItem(at: file) }
        return try Data(contentsOf: file, options: .mappedIfSafe)
    }

    // MARK: States

    /// When the server last gave the states of a card. A widget that cannot reach the server shows
    /// the states it read before, and this is how old they are.
    func statesDate(card: WidgetPictureElementsCardReference) -> Date? {
        data(in: file(for: "states-date-\(card.id)"))
            .flatMap { TimeInterval(String(decoding: $0, as: UTF8.self)) }
            .map { Date(timeIntervalSinceReferenceDate: $0) }
    }

    func statesWereRead(card: WidgetPictureElementsCardReference) {
        write(
            Data(String(Current.date().timeIntervalSinceReferenceDate).utf8),
            to: file(for: "states-date-\(card.id)")
        )
    }

    // MARK: Files

    private func file(for key: String) -> URL {
        let name = SHA256.hash(data: Data(key.utf8)).map { String(format: "%02x", $0) }.joined()
        return directory.appendingPathComponent(name)
    }

    private func data(in file: URL, maximumAge: TimeInterval = .infinity) -> Data? {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: file.path),
              let date = attributes[.modificationDate] as? Date,
              Current.date().timeIntervalSince(date) < maximumAge else { return nil }
        // Mapped, so that several large pictures do not all count as the widget's memory at once.
        return try? Data(contentsOf: file, options: .mappedIfSafe)
    }

    private func write(_ data: Data, to file: URL) {
        do {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            try data.write(to: file, options: .atomic)
        } catch {
            Current.Log.error("Picture elements widget failed to write its cache: \(error.localizedDescription)")
        }
    }
}
