import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Registries.Entries

extension RegistriesEntryStrings {
    /// The integrations' entries' words in the user's language, from the app's translations.
    static var app: RegistriesEntryStrings {
        var strings = RegistriesEntryStrings()
        strings.menu = FrontendStrings.uiCommonMenu
        strings.action = { value in
            switch value {
            case .reload: FrontendStrings.uiPanelConfigIntegrationsConfigEntryReload
            case .rename: FrontendStrings.uiPanelConfigIntegrationsConfigEntryRename
            case .copy: FrontendStrings.uiPanelConfigIntegrationsConfigEntryCopy
            case .diagnostics: FrontendStrings.uiPanelConfigIntegrationsConfigEntryDownloadDiagnostics
            case .reconfigure: FrontendStrings.uiPanelConfigIntegrationsConfigEntryReconfigure
            case .systemOptions: FrontendStrings.uiPanelConfigIntegrationsConfigEntrySystemOptions
            case .enable: FrontendStrings.uiCommonEnable
            case .disable: FrontendStrings.uiPanelConfigAutomationEditorActionsDisable
            case .delete: FrontendStrings.uiPanelConfigIntegrationsConfigEntryDelete
            }
        }
        strings.renameDialog = FrontendStrings.uiPanelConfigIntegrationsRenameDialog
        strings.renameInputLabel = FrontendStrings.uiPanelConfigIntegrationsRenameInputLabel
        strings.rename = FrontendStrings.uiCommonRename
        strings.copied = FrontendStrings.uiCommonCopiedClipboard
        strings.reloadConfirm = FrontendStrings.uiPanelConfigIntegrationsConfigEntryReloadConfirm
        strings.reloadRestartConfirm = FrontendStrings.uiPanelConfigIntegrationsConfigEntryReloadRestartConfirm
        strings.disableConfirmTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryDisableConfirmTitle,
            ["title": $0]
        ) }
        strings.disableConfirmText = FrontendStrings.uiPanelConfigIntegrationsConfigEntryDisableConfirmText
        strings.disableError = FrontendStrings.uiPanelConfigIntegrationsConfigEntryDisableError
        strings.disableRestartConfirm = FrontendStrings.uiPanelConfigIntegrationsConfigEntryDisableRestartConfirm
        strings.enableRestartConfirm = FrontendStrings.uiPanelConfigIntegrationsConfigEntryEnableRestartConfirm
        strings.deleteConfirmTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigEntryDeleteConfirmTitle,
            ["title": $0]
        ) }
        strings.deleteConfirmText = FrontendStrings.uiPanelConfigIntegrationsConfigEntryDeleteConfirmText
        strings.restartConfirm = FrontendStrings.uiPanelConfigIntegrationsConfigEntryRestartConfirm
        strings.credentialsDeleteTitle = FrontendStrings
            .uiPanelConfigIntegrationsConfigEntryApplicationCredentialsDeleteTitle
        strings.credentialsDeletePrompt = FrontendStrings
            .uiPanelConfigIntegrationsConfigEntryApplicationCredentialsDeletePrompt
        strings.credentialsDeleteDetail = FrontendStrings
            .uiPanelConfigIntegrationsConfigEntryApplicationCredentialsDeleteDetail
        strings.credentialsDeleteError = FrontendStrings
            .uiPanelConfigIntegrationsConfigEntryApplicationCredentialsDeleteErrorTitle
        strings.credentialsKeep = FrontendStrings.uiPanelConfigIntegrationsConfigEntryApplicationCredentialsDismiss
        strings.entries = Words.entries
        strings.systemOptionsTitle = { FrontendStrings.format(
            FrontendStrings.uiDialogsConfigEntrySystemOptionsTitle,
            ["integration": $0]
        ) }
        strings.enableNewEntitiesLabel = FrontendStrings.uiDialogsConfigEntrySystemOptionsEnableNewEntitiesLabel
        strings.enableNewEntitiesDescription = { FrontendStrings.format(
            FrontendStrings.uiDialogsConfigEntrySystemOptionsEnableNewEntitiesDescription,
            ["integration": $0]
        ) }
        strings.enablePollingLabel = FrontendStrings.uiDialogsConfigEntrySystemOptionsEnablePollingLabel
        strings.enablePollingDescription = { FrontendStrings.format(
            FrontendStrings.uiDialogsConfigEntrySystemOptionsEnablePollingDescription,
            ["integration": $0]
        ) }
        strings.restartHomeAssistant = FrontendStrings.uiDialogsConfigEntrySystemOptionsRestartHomeAssistant
        strings.systemOptionsUpdate = FrontendStrings.uiPanelConfigDevicesUpdate
        strings.credentialsCaption = FrontendStrings
            .uiPanelConfigIntegrationsConfigEntryApplicationCredentialsDeleteTitle
        strings.credentialsAdd = FrontendStrings.uiPanelConfigApplicationCredentialsPickerAddApplicationCredential
        strings.credentialsLoadFailed = FrontendStrings.uiPanelConfigApplicationCredentialsPickerLoadFailed
        strings.credentialsNone = FrontendStrings.uiComponentsDataTableNoData
        strings.credentialRemoveTitle = FrontendStrings.uiPanelConfigApplicationCredentialsPickerRemoveConfirmTitle
        strings.credentialRemoveText = FrontendStrings
            .uiPanelConfigApplicationCredentialsPickerRemoveSelectedConfirmText
        strings.credentialRemoveError = FrontendStrings
            .uiPanelConfigIntegrationsConfigEntryApplicationCredentialsDeleteErrorTitle
        strings.credentialEditorCaption = FrontendStrings.uiPanelConfigApplicationCredentialsEditorCaption
        strings.credentialEditorDescription = FrontendStrings.uiPanelConfigApplicationCredentialsEditorDescription
        strings.credentialViewDocumentation = FrontendStrings.uiPanelConfigApplicationCredentialsEditorViewDocumentation
        strings.credentialAdd = FrontendStrings.uiPanelConfigApplicationCredentialsEditorAdd
        strings.credentialIntegration = FrontendStrings.uiPanelConfigApplicationCredentialsEditorDomain
        strings.credentialName = FrontendStrings.uiPanelConfigApplicationCredentialsEditorName
        strings.credentialClientId = FrontendStrings.uiPanelConfigApplicationCredentialsEditorClientId
        strings.credentialClientIdHelper = FrontendStrings.uiPanelConfigApplicationCredentialsEditorClientIdHelper
        strings.credentialClientSecret = FrontendStrings.uiPanelConfigApplicationCredentialsEditorClientSecret
        strings.credentialClientSecretHelper = FrontendStrings
            .uiPanelConfigApplicationCredentialsEditorClientSecretHelper
        return strings
    }
}
