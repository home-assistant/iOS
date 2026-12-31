import CryptoKit
import Foundation
import Shared

/// Points at one card. A card has no identifier of its own, and its place in the dashboard changes
/// whenever a card is added, removed or moved, so it is known by what it shows: its picture and its
/// title.
struct WidgetPictureElementsCardReference: Equatable {
    private static let separator: Character = "|"
    /// Everything else, the separator too, is percent-encoded in an identifier.
    private static let unescaped = CharacterSet.alphanumerics.union(.init(charactersIn: "-._~/"))

    var serverId: String
    var dashboardPath: String
    /// The background of the card, without its query: that is usually a version, raised to make
    /// browsers load a new copy of the same picture.
    var picture: String
    var title: String?
    /// Which of the cards with this picture and title, for a dashboard that has several.
    var ordinal = 0

    var id: String {
        [serverId, dashboardPath, String(ordinal), picture, title ?? ""]
            .map { $0.addingPercentEncoding(withAllowedCharacters: Self.unescaped) ?? $0 }
            .joined(separator: String(Self.separator))
    }

    /// A name for what is kept about the card: the identifier itself can be too long for a file.
    var fileName: String {
        SHA256.hash(data: Data(id.utf8)).map { String(format: "%02x", $0) }.joined()
    }

    init(serverId: String, dashboardPath: String, picture: String, title: String? = nil, ordinal: Int = 0) {
        self.serverId = serverId
        self.dashboardPath = dashboardPath
        self.picture = picture
        self.title = title
        self.ordinal = ordinal
    }

    init?(id: String) {
        let parts = id.split(separator: Self.separator, omittingEmptySubsequences: false)
            .compactMap(\.removingPercentEncoding)
        guard parts.count == 5, let ordinal = Int(parts[2]) else { return nil }
        self.init(
            serverId: parts[0],
            dashboardPath: parts[1],
            picture: parts[3],
            title: parts[4].isEmpty ? nil : parts[4],
            ordinal: ordinal
        )
    }

    /// What finds each of a dashboard's cards again, in the order of the cards.
    static func references(
        serverId: String,
        dashboardPath: String,
        cards: [HADashboardPictureElementsCard]
    ) -> [WidgetPictureElementsCardReference] {
        var references: [WidgetPictureElementsCardReference] = []
        for card in cards {
            var reference = WidgetPictureElementsCardReference(
                serverId: serverId,
                dashboardPath: dashboardPath,
                picture: picture(of: card),
                title: title(of: card)
            )
            reference.ordinal = references.filter { $0.shows(reference) }.count
            references.append(reference)
        }
        return references
    }

    /// `nil` when the dashboard no longer has the card. The card that took its place is another
    /// card, which the widget was never asked to show.
    func card(in cards: [HADashboardPictureElementsCard]) -> HADashboardPictureElementsCard? {
        let references = Self.references(serverId: serverId, dashboardPath: dashboardPath, cards: cards)
        return references.firstIndex(of: self).map { cards[$0] }
    }

    private func shows(_ other: WidgetPictureElementsCardReference) -> Bool {
        picture == other.picture && title == other.title
    }

    private static func picture(of card: HADashboardPictureElementsCard) -> String {
        let source = card.image?.source ?? ""
        return String(source.prefix { $0 != "?" })
    }

    private static func title(of card: HADashboardPictureElementsCard) -> String? {
        card.title.flatMap { $0.isEmpty ? nil : $0 }
    }
}
