import Foundation
import HAKit

/// What a search of the server finds, and in what order: the rules of the frontend's quick bar
/// (`ha-quick-bar`), whose entities, devices and areas it lists the way its pickers do.
public enum DashboardSearch {
    /// The entities, devices and areas of the server, each as a result.
    ///
    /// Devices and areas are an administrator's to search, as in the frontend.
    ///
    /// - Parameter entities: the states the server sent.
    public static func items(
        entities: some Sequence<HAEntity>,
        presenter: DashboardEntityPresenter
    ) -> [DashboardSearchItem] {
        let hass = presenter.hass
        var items: [DashboardSearchItem] = entities.map { entity in
            let context = hass.context(of: entity.entityId)
            let deviceName = context.device?.displayName
            let name = presenter.name(entityId: entity.entityId, entity: entity)
            return DashboardSearchItem(
                kind: .entity,
                target: .entity(entity.entityId),
                title: name,
                secondary: secondaryLine([context.area?.name, deviceName == name ? nil : deviceName]),
                keywords: [entity.entityId],
                icon: presenter.icon(entityId: entity.entityId, entity: entity)
            )
        }
        guard hass.user?.isAdmin == true else {
            return items
        }
        let areasById = Dictionary(hass.areas.map { ($0.areaId, $0) }, uniquingKeysWith: { first, _ in first })
        items += hass.devices.values.compactMap { device in
            guard let name = device.displayName, !name.isEmpty else {
                return nil
            }
            return DashboardSearchItem(
                kind: .device,
                target: .device(device.id),
                title: name,
                secondary: device.areaId.flatMap { areasById[$0]?.name },
                icon: .devicesIcon
            )
        }
        let floorsById = Dictionary(hass.floors.map { ($0.floorId, $0) }, uniquingKeysWith: { first, _ in first })
        items += hass.areas.map { area in
            DashboardSearchItem(
                kind: .area,
                target: .area(area.areaId),
                title: area.name,
                secondary: area.floorId.flatMap { floorsById[$0]?.name },
                icon: area.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .textureBoxIcon) }
                    ?? .textureBoxIcon
            )
        }
        return items
    }

    /// The results a search finds, the best first.
    ///
    /// Every word of the search has to be found, in the title, the line under it or what the
    /// result is otherwise known by, whatever the case and accents. A title that starts with the
    /// search comes first, then one with a word that starts with it, then one that has it, then
    /// the rest; alike ones are in the order of their titles. With no search, everything is
    /// found, in the order of the titles.
    public static func results(_ items: [DashboardSearchItem], matching query: String) -> [DashboardSearchItem] {
        let terms = Self.terms(query)
        guard !terms.isEmpty else {
            return items.sorted(by: titleOrder)
        }
        let phrase = fold(query.trimmingCharacters(in: .whitespacesAndNewlines))
        return items
            .compactMap { item -> (item: DashboardSearchItem, rank: Int)? in
                let title = fold(item.title)
                let haystack = ([title] + [item.secondary].compactMap { $0 }.map(fold) + item.keywords.map(fold))
                    .joined(separator: " ")
                guard terms.allSatisfy(haystack.contains) else {
                    return nil
                }
                return (item, rank(title: title, phrase: phrase, firstTerm: terms[0]))
            }
            .sorted { lhs, rhs in
                lhs.rank != rhs.rank ? lhs.rank < rhs.rank : titleOrder(lhs.item, rhs.item)
            }
            .map(\.item)
    }

    /// The words of a search, folded.
    static func terms(_ query: String) -> [String] {
        fold(query).split(whereSeparator: \.isWhitespace).map(String.init)
    }

    private static func rank(title: String, phrase: String, firstTerm: String) -> Int {
        if title.hasPrefix(phrase) {
            return 0
        }
        if title.split(whereSeparator: { !$0.isLetter && !$0.isNumber }).contains(where: { $0.hasPrefix(firstTerm) }) {
            return 1
        }
        if title.contains(firstTerm) {
            return 2
        }
        return 3
    }

    private static func titleOrder(_ lhs: DashboardSearchItem, _ rhs: DashboardSearchItem) -> Bool {
        lhs.title.localizedStandardCompare(rhs.title) == .orderedAscending
    }

    /// Text as a search compares it: without case or accents.
    static func fold(_ text: String) -> String {
        text.folding(options: [.caseInsensitive, .diacriticInsensitive, .widthInsensitive], locale: nil)
    }

    private static func secondaryLine(_ parts: [String?]) -> String? {
        let parts = parts.compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: DashboardEntityPresenter.separator)
    }
}
