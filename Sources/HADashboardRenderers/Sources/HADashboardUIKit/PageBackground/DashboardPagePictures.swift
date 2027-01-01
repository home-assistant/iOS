import Combine
import HAKit
import UIKit

/// The pictures behind a server's pages, fetched once: going from one view to the next keeps the
/// picture they share on screen. An image entity's is fetched again when it has another.
@MainActor
final class DashboardPagePictures {
    /// One for each server's context, for as long as that lives.
    private static let all = NSMapTable<DashboardContext, DashboardPagePictures>.weakToStrongObjects()

    static func pictures(for context: DashboardContext) -> DashboardPagePictures {
        if let pictures = all.object(forKey: context) {
            return pictures
        }
        let pictures = DashboardPagePictures()
        all.setObject(pictures, forKey: context)
        return pictures
    }

    /// Full-screen pictures are large, and few are on screen in turn.
    private static let limit = 4
    /// Longer than any iPhone's or iPad's screen, in pixels.
    private nonisolated static let longestSide: CGFloat = 2800
    private static let imageEntityPrefix = "media-source://image/"

    private struct Held {
        let picture: DashboardPagePicture
        /// Which of an image entity's pictures it is: see ``version(of:context:)``.
        let version: String?
    }

    private var pictures: [String: Held] = [:]
    private var order: [String] = []

    /// One that has been fetched before; an image entity's may be the one before the latest.
    func picture(at address: String) -> DashboardPagePicture? {
        pictures[address]?.picture
    }

    /// Fetches one, unless it has been before. `nil` when it cannot be had or is no picture. Where
    /// only the latest of an image entity's cannot be had, the one before it stays.
    func load(_ address: String, context: DashboardContext) async -> DashboardPagePicture? {
        let version = Self.version(of: address, context: context)
        if let held = pictures[address], held.version == version {
            return held.picture
        }
        guard let data = await context.pictureData(at: address),
              let picture = await Self.picture(from: data) else {
            return pictures[address]?.picture
        }
        if let held = pictures[address], version != Self.version(of: address, context: context) {
            // The entity has moved on, and what is held may be newer than this answer.
            return held.picture
        }
        pictures[address] = Held(picture: picture, version: version)
        order.removeAll { $0 == address }
        order.append(address)
        if order.count > Self.limit {
            pictures[order.removeFirst()] = nil
        }
        return picture
    }

    /// Which picture an image entity has now: another state or another address is another picture,
    /// as it is to the frontend. `nil` for any other address, whose picture never changes.
    static func version(of address: String, context: DashboardContext) -> String? {
        imageEntityId(in: address).map { version(of: context.states.entity($0)) }
    }

    /// The versions of the image entities' pictures among the addresses, by address: as they are
    /// now, and then whenever one changes.
    static func versions(
        of addresses: [String],
        context: DashboardContext
    ) -> AnyPublisher<[String: String], Never> {
        let start = Just([String: String]()).eraseToAnyPublisher()
        return Set(addresses).reduce(start) { versions, address in
            guard let entityId = imageEntityId(in: address) else {
                return versions
            }
            return versions
                .combineLatest(context.states.observable(for: entityId).$entity) { versions, entity in
                    versions.merging([address: version(of: entity)]) { $1 }
                }
                .eraseToAnyPublisher()
        }
        .removeDuplicates()
        .eraseToAnyPublisher()
    }

    private static func imageEntityId(in address: String) -> String? {
        address.hasPrefix(imageEntityPrefix) ? String(address.dropFirst(imageEntityPrefix.count)) : nil
    }

    private nonisolated static func version(of entity: HAEntity?) -> String {
        guard let entity else {
            return ""
        }
        return [entity.state, entity.attributes.dictionary["entity_picture"] as? String ?? ""].joined(separator: "|")
    }

    private nonisolated static func picture(from data: Data) async -> DashboardPagePicture? {
        guard let image = UIImage(data: data), image.size.width > 0, image.size.height > 0 else {
            return nil
        }
        let scale = longestSide / max(image.size.width, image.size.height)
        // Decoded here, away from the main thread, and no larger than a screen has use for.
        let ready = if scale < 1 {
            await image.byPreparingThumbnail(ofSize: CGSize(
                width: image.size.width * scale,
                height: image.size.height * scale
            ))
        } else {
            await image.byPreparingForDisplay()
        }
        return DashboardPagePicture(image: ready ?? image, size: image.size)
    }
}
