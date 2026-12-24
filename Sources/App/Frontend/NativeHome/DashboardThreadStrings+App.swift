import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.Thread

extension DashboardThreadStrings {
    /// The Thread panel's words in the user's language, from the app's translations.
    static var app: DashboardThreadStrings {
        var strings = DashboardThreadStrings()
        strings.otherNetworks = Words.otherNetworks
        strings.myNetwork = Words.myNetwork
        strings.noPreferredNetwork = Words.noPreferredNetwork
        strings.moreInfo = Words.moreInfo
        strings.addOpenThreadBorderRouter = Words.addOpenThreadBorderRouter
        strings.resetBorderRouter = Words.resetBorderRouter
        strings.addToMyNetwork = Words.addToMyNetwork
        strings.defaultRouterNotFound = Words.defaultRouterNotFound
        strings.defaultRouter = Words.defaultRouter
        strings.setDefaultRouter = Words.setDefaultRouter
        strings.noRoutersOtbrNetwork = Words.noRoutersOtbrNetwork
        strings.addDatasetFromTlv = Words.addDatasetFromTlv
        strings.addDataset = Words.addDataset
        strings.addDatasetLabel = Words.addDatasetLabel
        strings.addDatasetButton = Words.addDatasetButton
        strings.confirmResetBorderRouter = Words.confirmResetBorderRouter
        strings.confirmResetBorderRouterText = Words.confirmResetBorderRouterText
        strings.confirmSetDatasetBorderRouter = Words.confirmSetDatasetBorderRouter
        strings.confirmSetDatasetBorderRouterText = Words.confirmSetDatasetBorderRouterText
        strings.otbrConfigFailed = Words.otbrConfigFailed
        strings.confirmDeleteDataset = { Words.confirmDeleteDataset($0) }
        strings.confirmDeleteDatasetText = Words.confirmDeleteDatasetText
        strings.noBorderRouters = Words.noBorderRouters
        strings.noPreferredRouter = Words.noPreferredRouter
        strings.borderRouters = { $0 == 1 ? Words.BorderRouters.one($0) : Words.BorderRouters.other($0) }
        strings.managedByHomeAssistant = Words.managedByHomeAssistant
        strings.operationalDataset = Words.operationalDataset
        strings.changeChannel = Words.changeChannel
        strings.changeChannelInitiatedTitle = Words.changeChannelInitiatedTitle
        strings.changeChannelInitiatedText = { a0 in
            a0 == 1
                ? Words.ChangeChannelInitiatedText.one(a0)
                : Words.ChangeChannelInitiatedText.other(a0)
        }
        strings.changeChannelInvalid = Words.changeChannelInvalid
        strings.changeChannelLabel = Words.changeChannelLabel
        strings.changeChannelMultiprotocolEnabledTitle = Words.changeChannelMultiprotocolEnabledTitle
        strings.changeChannelMultiprotocolEnabledText = Words.changeChannelMultiprotocolEnabledText
        strings.changeChannelRange = Words.changeChannelRange
        strings.changeChannelText = Words.changeChannelText
        strings.networkInfoTitle = Words.networkInfoTitle
        strings.networkInfoDescription = Words.networkInfoDescription
        strings.networkInfoNavLabel = { Words.networkInfoNavLabel($0) }
        strings.networkInfoNetworkName = Words.networkInfoNetworkName
        strings.networkInfoChannel = Words.networkInfoChannel
        strings.networkInfoPanId = Words.networkInfoPanId
        strings.networkInfoExtendedPanId = Words.networkInfoExtendedPanId
        strings.networkInfoDatasetId = Words.networkInfoDatasetId
        strings.networkInfoOtbrUrl = Words.networkInfoOtbrUrl
        strings.networkInfoActiveDatasetTlvs = Words.networkInfoActiveDatasetTlvs
        strings.networkInfoLoadingOtbr = Words.networkInfoLoadingOtbr
        strings.networkInfoNotFound = Words.networkInfoNotFound
        strings.threadNetworkDeleteCredentials = Words.threadNetworkDeleteCredentials
        strings.threadNetworkSendCredentialsHa = Words.threadNetworkSendCredentialsHa
        strings.threadNetworkSendCredentialsHaDescription = Words.threadNetworkSendCredentialsHaDescription
        strings.threadNetworkSendCredentialsPhone = Words.threadNetworkSendCredentialsPhone
        strings.threadNetworkSendCredentialsPhoneDescription = Words.threadNetworkSendCredentialsPhoneDescription
        strings.threadNetworkMakePreferred = Words.threadNetworkMakePreferred
        return strings
    }
}
