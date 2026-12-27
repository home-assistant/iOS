import Shared

extension DashboardStrings {
    /// What the screens that edit, reset and copy the favourites of a light, a cover or a valve
    /// say.
    mutating func applyFavorites() {
        favoritesEditColors = FrontendStrings.uiDialogsMoreInfoControlLightEditMode
        favoritesResetColors = FrontendStrings.uiDialogsMoreInfoControlLightResetFavorites
        favoritesResetText = { domain in
            switch domain {
            case .light: FrontendStrings.uiDialogsMoreInfoControlLightResetFavoritesText
            case .valve: FrontendStrings.uiDialogsMoreInfoControlValveResetFavoritesText
            default: FrontendStrings.uiDialogsMoreInfoControlCoverResetFavoritesText
            }
        }
        favoritesReset = FrontendStrings.uiPanelConfigCloudAccountReset
        favoritesCopy = L10n.copyLabel
        favoritesCopyEntities = FrontendStrings.uiDialogsMqttDeviceDebugInfoEntities
        favoritesCopyHelper = { domain in
            switch domain {
            case .light: FrontendStrings.uiDialogsMoreInfoControlLightCopyFavoritesHelper
            case .valve: FrontendStrings.uiDialogsMoreInfoControlValveCopyFavoritesHelper
            default: FrontendStrings.uiDialogsMoreInfoControlCoverCopyFavoritesHelper
            }
        }
        favoritesCopyFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigCommonMultiselectFailed,
            ["number": $0]
        ) }
        favoriteAdd = { kind in
            switch kind {
            case .colors: FrontendStrings.uiDialogsMoreInfoControlLightFavoriteColorAdd
            case .positions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoritePositionAdd
            case .tiltPositions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoriteTiltPositionAdd
            }
        }
        favoriteAddTitle = { kind in
            switch kind {
            case .colors: FrontendStrings.uiDialogsMoreInfoControlLightFavoriteColorAddTitle
            case .positions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoritePositionAddTitle
            case .tiltPositions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoriteTiltPositionAddTitle
            }
        }
        favoriteEditTitle = { kind in
            switch kind {
            case .colors: FrontendStrings.uiDialogsMoreInfoControlLightFavoriteColorEditTitle
            case .positions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoritePositionEditTitle
            case .tiltPositions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoriteTiltPositionEditTitle
            }
        }
        favoriteDelete = { kind, number in
            switch kind {
            case .colors: FrontendStrings.format(
                    FrontendStrings.uiDialogsMoreInfoControlLightFavoriteColorDelete,
                    ["number": number]
                )
            case .positions: FrontendStrings.format(
                    FrontendStrings.uiDialogsMoreInfoControlCoverFavoritePositionDelete,
                    ["number": number]
                )
            case .tiltPositions: FrontendStrings.format(
                    FrontendStrings.uiDialogsMoreInfoControlCoverFavoriteTiltPositionDelete,
                    ["number": number]
                )
            }
        }
        favoriteDeleteTitle = { kind in
            switch kind {
            case .colors: FrontendStrings.uiDialogsMoreInfoControlLightFavoriteColorDeleteConfirmTitle
            case .positions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoritePositionDeleteConfirmTitle
            case .tiltPositions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoriteTiltPositionDeleteConfirmTitle
            }
        }
        favoriteDeleteText = { kind in
            switch kind {
            case .colors: FrontendStrings.uiDialogsMoreInfoControlLightFavoriteColorDeleteConfirmText
            case .positions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoritePositionDeleteConfirmText
            case .tiltPositions: FrontendStrings.uiDialogsMoreInfoControlCoverFavoriteTiltPositionDeleteConfirmText
            }
        }
        favoriteEditColor = { FrontendStrings.format(
            FrontendStrings.uiDialogsMoreInfoControlLightFavoriteColorEdit,
            ["number": $0]
        ) }
        favoriteSave = L10n.saveLabel
        favoriteColorMode = FrontendStrings.uiDialogsMoreInfoControlLightColorPickerModeColor
        favoriteTemperatureMode = FrontendStrings.uiDialogsMoreInfoControlClimateTemperature
    }
}
