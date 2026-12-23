import Shared

extension DashboardStrings {
    /// What the screens that edit, reset and copy the favourites of a light, a cover or a valve
    /// say.
    mutating func applyFavorites() {
        favoritesEditColors = L10n.NativeHome.MoreInfo.Favorites.editColors
        favoritesResetColors = L10n.NativeHome.MoreInfo.Favorites.resetColors
        favoritesResetText = { domain in
            switch domain {
            case .light: L10n.NativeHome.MoreInfo.Favorites.ResetText.light
            case .valve: L10n.NativeHome.MoreInfo.Favorites.ResetText.valve
            default: L10n.NativeHome.MoreInfo.Favorites.ResetText.cover
            }
        }
        favoritesReset = L10n.NativeHome.MoreInfo.Favorites.resetConfirm
        favoritesCopy = L10n.copyLabel
        favoritesCopyEntities = L10n.NativeHome.MoreInfo.Favorites.copyEntities
        favoritesCopyHelper = { domain in
            switch domain {
            case .light: L10n.NativeHome.MoreInfo.Favorites.CopyHelper.light
            case .valve: L10n.NativeHome.MoreInfo.Favorites.CopyHelper.valve
            default: L10n.NativeHome.MoreInfo.Favorites.CopyHelper.cover
            }
        }
        favoritesCopyFailed = { L10n.NativeHome.MoreInfo.Favorites.copyFailed($0) }
        favoriteAdd = { kind in
            switch kind {
            case .colors: L10n.NativeHome.MoreInfo.Favorites.Colors.add
            case .positions: L10n.NativeHome.MoreInfo.Favorites.Positions.add
            case .tiltPositions: L10n.NativeHome.MoreInfo.Favorites.TiltPositions.add
            }
        }
        favoriteAddTitle = { kind in
            switch kind {
            case .colors: L10n.NativeHome.MoreInfo.Favorites.Colors.addTitle
            case .positions: L10n.NativeHome.MoreInfo.Favorites.Positions.addTitle
            case .tiltPositions: L10n.NativeHome.MoreInfo.Favorites.TiltPositions.addTitle
            }
        }
        favoriteEditTitle = { kind in
            switch kind {
            case .colors: L10n.NativeHome.MoreInfo.Favorites.Colors.editTitle
            case .positions: L10n.NativeHome.MoreInfo.Favorites.Positions.editTitle
            case .tiltPositions: L10n.NativeHome.MoreInfo.Favorites.TiltPositions.editTitle
            }
        }
        favoriteDelete = { kind, number in
            switch kind {
            case .colors: L10n.NativeHome.MoreInfo.Favorites.Colors.delete(number)
            case .positions: L10n.NativeHome.MoreInfo.Favorites.Positions.delete(number)
            case .tiltPositions: L10n.NativeHome.MoreInfo.Favorites.TiltPositions.delete(number)
            }
        }
        favoriteDeleteTitle = { kind in
            switch kind {
            case .colors: L10n.NativeHome.MoreInfo.Favorites.Colors.deleteTitle
            case .positions: L10n.NativeHome.MoreInfo.Favorites.Positions.deleteTitle
            case .tiltPositions: L10n.NativeHome.MoreInfo.Favorites.TiltPositions.deleteTitle
            }
        }
        favoriteDeleteText = { kind in
            switch kind {
            case .colors: L10n.NativeHome.MoreInfo.Favorites.Colors.deleteText
            case .positions: L10n.NativeHome.MoreInfo.Favorites.Positions.deleteText
            case .tiltPositions: L10n.NativeHome.MoreInfo.Favorites.TiltPositions.deleteText
            }
        }
        favoriteEditColor = { L10n.NativeHome.MoreInfo.Favorites.editColorNumber($0) }
        favoriteSave = L10n.saveLabel
        favoriteColorMode = L10n.NativeHome.MoreInfo.Favorites.Mode.color
        favoriteTemperatureMode = L10n.NativeHome.MoreInfo.Favorites.Mode.temperature
    }
}
