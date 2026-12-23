import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Registries.Entries

extension RegistriesEntryStrings {
    /// The integrations' entries' words in the user's language, from the app's translations.
    static var app: RegistriesEntryStrings {
        var strings = RegistriesEntryStrings()
        strings.menu = Words.menu
        strings.action = { value in
            switch value {
            case .reload: Words.Action.reload
            case .rename: Words.Action.rename
            case .copy: Words.Action.copy
            case .diagnostics: Words.Action.diagnostics
            case .reconfigure: Words.Action.reconfigure
            case .systemOptions: Words.Action.systemOptions
            case .enable: Words.Action.enable
            case .disable: Words.Action.disable
            case .delete: Words.Action.delete
            }
        }
        strings.renameDialog = Words.renameDialog
        strings.renameInputLabel = Words.renameInputLabel
        strings.rename = Words.rename
        strings.copied = Words.copied
        strings.reloadConfirm = Words.reloadConfirm
        strings.reloadRestartConfirm = Words.reloadRestartConfirm
        strings.disableConfirmTitle = { Words.disableConfirmTitle($0) }
        strings.disableConfirmText = Words.disableConfirmText
        strings.disableError = Words.disableError
        strings.disableRestartConfirm = Words.disableRestartConfirm
        strings.enableRestartConfirm = Words.enableRestartConfirm
        strings.deleteConfirmTitle = { Words.deleteConfirmTitle($0) }
        strings.deleteConfirmText = Words.deleteConfirmText
        strings.restartConfirm = Words.restartConfirm
        strings.credentialsDeleteTitle = Words.credentialsDeleteTitle
        strings.credentialsDeletePrompt = Words.credentialsDeletePrompt
        strings.credentialsDeleteDetail = Words.credentialsDeleteDetail
        strings.credentialsDeleteError = Words.credentialsDeleteError
        strings.credentialsKeep = Words.credentialsKeep
        strings.entries = Words.entries
        strings.systemOptionsTitle = { Words.systemOptionsTitle($0) }
        strings.enableNewEntitiesLabel = Words.enableNewEntitiesLabel
        strings.enableNewEntitiesDescription = { Words.enableNewEntitiesDescription($0) }
        strings.enablePollingLabel = Words.enablePollingLabel
        strings.enablePollingDescription = { Words.enablePollingDescription($0) }
        strings.restartHomeAssistant = Words.restartHomeAssistant
        strings.systemOptionsUpdate = Words.systemOptionsUpdate
        strings.credentialsCaption = Words.credentialsCaption
        strings.credentialsAdd = Words.credentialsAdd
        strings.credentialsLoadFailed = Words.credentialsLoadFailed
        strings.credentialsNone = Words.credentialsNone
        strings.credentialRemoveTitle = Words.credentialRemoveTitle
        strings.credentialRemoveText = Words.credentialRemoveText
        strings.credentialRemoveError = Words.credentialRemoveError
        strings.credentialEditorCaption = Words.credentialEditorCaption
        strings.credentialEditorDescription = Words.credentialEditorDescription
        strings.credentialViewDocumentation = Words.credentialViewDocumentation
        strings.credentialAdd = Words.credentialAdd
        strings.credentialIntegration = Words.credentialIntegration
        strings.credentialName = Words.credentialName
        strings.credentialClientId = Words.credentialClientId
        strings.credentialClientIdHelper = Words.credentialClientIdHelper
        strings.credentialClientSecret = Words.credentialClientSecret
        strings.credentialClientSecretHelper = Words.credentialClientSecretHelper
        return strings
    }
}
