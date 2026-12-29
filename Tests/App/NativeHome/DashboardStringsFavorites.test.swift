import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words of the screens that edit, reset and copy an entity's favourites: in English they are
/// the kit's own, for each kind of favourite and each domain that has them.
struct DashboardStringsFavoritesTests {
    private let strings = DashboardStrings.app
    private let english = DashboardStrings()

    @Test func theWordsAreTheKitsOwnInEnglish() {
        let words: [KeyPath<DashboardStrings, String>] = [
            \.moreInfoEditFavorites, \.moreInfoResetFavorites, \.moreInfoCopyFavorites, \.favoritesEditColors,
            \.favoritesResetColors, \.favoritesReset, \.favoritesCopy, \.favoritesCopyEntities, \.favoriteSave,
            \.favoriteColorMode, \.favoriteTemperatureMode,
        ]
        for word in words {
            #expect(strings[keyPath: word] == english[keyPath: word])
        }
        #expect(strings.favoritesCopyFailed(3) == english.favoritesCopyFailed(3))
        #expect(strings.favoriteEditColor(2) == english.favoriteEditColor(2))
    }

    @Test(arguments: EntityFavoritesKind.allCases) func eachKindIsNamed(_ kind: EntityFavoritesKind) {
        #expect(strings.favoriteAdd(kind) == english.favoriteAdd(kind))
        #expect(strings.favoriteAddTitle(kind) == english.favoriteAddTitle(kind))
        #expect(strings.favoriteEditTitle(kind) == english.favoriteEditTitle(kind))
        #expect(strings.favoriteDelete(kind, 4) == english.favoriteDelete(kind, 4))
        #expect(strings.favoriteDeleteTitle(kind) == english.favoriteDeleteTitle(kind))
        #expect(strings.favoriteDeleteText(kind) == english.favoriteDeleteText(kind))
    }

    @Test(arguments: [Domain.light, .cover, .valve]) func eachDomainIsNamed(_ domain: Domain) {
        #expect(strings.favoritesResetText(domain) == english.favoritesResetText(domain))
        #expect(strings.favoritesCopyHelper(domain) == english.favoritesCopyHelper(domain))
    }
}
