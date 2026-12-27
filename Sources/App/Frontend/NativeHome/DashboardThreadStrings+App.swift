import HADashboardPanelsKit
import Shared

extension DashboardThreadStrings {
    /// The Thread panel's words in the user's language, from the app's translations.
    static var app: DashboardThreadStrings {
        var strings = DashboardThreadStrings()
        strings.otherNetworks = FrontendStrings.uiPanelConfigThreadOtherNetworks
        strings.myNetwork = FrontendStrings.uiPanelConfigThreadMyNetwork
        strings.noPreferredNetwork = FrontendStrings.uiPanelConfigThreadNoPreferredNetwork
        strings.moreInfo = FrontendStrings.uiPanelConfigThreadMoreInfo
        strings.addOpenThreadBorderRouter = FrontendStrings.uiPanelConfigThreadAddOpenThreadBorderRouter
        strings.resetBorderRouter = FrontendStrings.uiPanelConfigThreadResetBorderRouter
        strings.addToMyNetwork = FrontendStrings.uiPanelConfigThreadAddToMyNetwork
        strings.defaultRouterNotFound = FrontendStrings.uiPanelConfigThreadDefaultRouterNotFound
        strings.defaultRouter = FrontendStrings.uiPanelConfigThreadDefaultRouter
        strings.setDefaultRouter = FrontendStrings.uiPanelConfigThreadSetDefaultRouter
        strings.noRoutersOtbrNetwork = FrontendStrings.uiPanelConfigThreadNoRoutersOtbrNetwork
        strings.addDatasetFromTlv = FrontendStrings.uiPanelConfigThreadAddDatasetFromTlv
        strings.addDataset = FrontendStrings.uiPanelConfigThreadAddDataset
        strings.addDatasetLabel = FrontendStrings.uiPanelConfigThreadAddDatasetLabel
        strings.addDatasetButton = FrontendStrings.uiPanelConfigThreadAddDatasetButton
        strings.confirmResetBorderRouter = FrontendStrings.uiPanelConfigThreadConfirmResetBorderRouter
        strings.confirmResetBorderRouterText = FrontendStrings.uiPanelConfigThreadConfirmResetBorderRouterText
        strings.confirmSetDatasetBorderRouter = FrontendStrings.uiPanelConfigThreadConfirmSetDatasetBorderRouter
        strings.confirmSetDatasetBorderRouterText = FrontendStrings.uiPanelConfigThreadConfirmSetDatasetBorderRouterText
        strings.otbrConfigFailed = FrontendStrings.uiPanelConfigThreadOtbrConfigFailed
        strings.confirmDeleteDataset = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigThreadConfirmDeleteDataset,
            ["name": $0]
        ) }
        strings.confirmDeleteDatasetText = FrontendStrings.uiPanelConfigThreadConfirmDeleteDatasetText
        strings.noBorderRouters = FrontendStrings.uiPanelConfigThreadNoBorderRouters
        strings.noPreferredRouter = FrontendStrings.uiPanelConfigThreadNoPreferredRouter
        strings
            .borderRouters = { FrontendStrings.format(FrontendStrings.uiPanelConfigThreadBorderRouters, ["count": $0]) }
        strings.managedByHomeAssistant = FrontendStrings.uiPanelConfigThreadManagedByHomeAssistant
        strings.operationalDataset = FrontendStrings.uiPanelConfigThreadOperationalDataset
        strings.changeChannel = FrontendStrings.uiPanelConfigThreadChangeChannel
        strings.changeChannelInitiatedTitle = FrontendStrings.uiPanelConfigThreadChangeChannelInitiatedTitle
        strings.changeChannelInitiatedText = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigThreadChangeChannelInitiatedText,
            ["delay": $0]
        ) }
        strings.changeChannelInvalid = FrontendStrings.uiPanelConfigThreadChangeChannelInvalid
        strings.changeChannelLabel = FrontendStrings.uiPanelConfigThreadChangeChannelLabel
        strings.changeChannelMultiprotocolEnabledTitle = FrontendStrings
            .uiPanelConfigThreadChangeChannelMultiprotocolEnabledTitle
        strings.changeChannelMultiprotocolEnabledText = FrontendStrings
            .uiPanelConfigThreadChangeChannelMultiprotocolEnabledText
        strings.changeChannelRange = FrontendStrings.uiPanelConfigThreadChangeChannelRange
        strings.changeChannelText = FrontendStrings.uiPanelConfigThreadChangeChannelText
        strings.networkInfoTitle = FrontendStrings.uiPanelConfigThreadNetworkInfoTitle
        strings.networkInfoDescription = FrontendStrings.uiPanelConfigThreadNetworkInfoDescription
        strings.networkInfoNavLabel = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigThreadNetworkInfoNavLabel,
            ["name": $0]
        ) }
        strings.networkInfoNetworkName = FrontendStrings.uiPanelConfigThreadNetworkInfoNetworkName
        strings.networkInfoChannel = FrontendStrings.uiPanelConfigThreadNetworkInfoChannel
        strings.networkInfoPanId = FrontendStrings.uiPanelConfigThreadNetworkInfoPanId
        strings.networkInfoExtendedPanId = FrontendStrings.uiPanelConfigThreadNetworkInfoExtendedPanId
        strings.networkInfoDatasetId = FrontendStrings.uiPanelConfigThreadNetworkInfoDatasetId
        strings.networkInfoOtbrUrl = FrontendStrings.uiPanelConfigThreadNetworkInfoOtbrUrl
        strings.networkInfoActiveDatasetTlvs = FrontendStrings.uiPanelConfigThreadNetworkInfoActiveDatasetTlvs
        strings.networkInfoLoadingOtbr = FrontendStrings.uiPanelConfigThreadNetworkInfoLoadingOtbr
        strings.networkInfoNotFound = FrontendStrings.uiPanelConfigThreadNetworkInfoNotFound
        strings.threadNetworkDeleteCredentials = FrontendStrings.uiPanelConfigThreadThreadNetworkDeleteCredentials
        strings.threadNetworkSendCredentialsHa = FrontendStrings.uiPanelConfigThreadThreadNetworkSendCredentialsHa
        strings.threadNetworkSendCredentialsHaDescription = FrontendStrings
            .uiPanelConfigThreadThreadNetworkSendCredentialsHaDescription
        strings.threadNetworkSendCredentialsPhone = FrontendStrings.uiPanelConfigThreadThreadNetworkSendCredentialsPhone
        strings.threadNetworkSendCredentialsPhoneDescription = FrontendStrings
            .uiPanelConfigThreadThreadNetworkSendCredentialsPhoneDescription
        strings.threadNetworkMakePreferred = FrontendStrings.uiPanelConfigThreadThreadNetworkMakePreferred
        return strings
    }
}
