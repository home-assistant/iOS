import AppIntents
import Foundation
import SFSafeSymbols

@available(macOS 13.0, *)
struct SFSymbolEntity: AppEntity {
    static let typeDisplayRepresentation = TypeDisplayRepresentation(name: "Icon")

    static let defaultQuery = IntentSFSymbolAppEntityQuery()

    var id: String
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(id)", image: .init(systemName: id))
    }
}

@available(macOS 13.0, *)
struct IntentSFSymbolAppEntityQuery: EntityQuery, EntityStringQuery {
    /// The most icons one list returns. The picker runs in the widget extension, which has little memory
    /// and time to spare, so it is never handed the whole catalog.
    private static let limit = 100

    /// Every symbol, sorted by name, built once per process instead of on every query.
    private static let symbols: [SFSymbolEntity] = SFSymbol.allSymbols
        .map(\.rawValue)
        .sorted()
        .map { SFSymbolEntity(id: $0) }

    func entities(for identifiers: [String]) async throws -> [SFSymbolEntity] {
        if identifiers.isEmpty {
            return Array(Self.symbols.prefix(Self.limit))
        } else {
            let identifiers = Set(identifiers)
            return Array(Self.symbols.filter { identifiers.contains($0.id) }.prefix(Self.limit))
        }
    }

    func entities(matching string: String) async throws -> IntentItemCollection<SFSymbolEntity> {
        let query = string.lowercased()
        let matches = Self.symbols.filter { $0.id.contains(query) }
        // Names that start with the search come first, so the cap does not push them out.
        let ranked = matches.filter { $0.id.hasPrefix(query) } + matches.filter { !$0.id.hasPrefix(query) }
        return .init(items: Array(ranked.prefix(Self.limit)))
    }

    func suggestedEntities() async throws -> IntentItemCollection<SFSymbolEntity> {
        .init(items: Array(Self.symbols.prefix(Self.limit)))
    }
}
