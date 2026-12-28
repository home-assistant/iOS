import Foundation
import HADashboardPanelsKit

/// The words of the Thread panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
struct DashboardThreadStrings {
    // MARK: `ui.panel.config.thread`

    /// `ui.panel.config.thread.other_networks`
    var otherNetworks = "Other networks"
    /// `ui.panel.config.thread.my_network`
    var myNetwork = "Preferred network"
    /// `ui.panel.config.thread.no_preferred_network`
    var noPreferredNetwork = "You don't have a preferred network yet."
    /// `ui.panel.config.thread.more_info`
    var moreInfo = "More information"
    /// `ui.panel.config.thread.add_open_thread_border_router`
    var addOpenThreadBorderRouter = "Add an OpenThread border router"
    /// `ui.panel.config.thread.reset_border_router`
    var resetBorderRouter = "Reset border router"
    /// `ui.panel.config.thread.add_to_my_network`
    var addToMyNetwork = "Add to preferred network"
    /// `ui.panel.config.thread.default_router_not_found`
    var defaultRouterNotFound =
        "The border router used for Android + iOS credentials for this network could not be found."
    /// `ui.panel.config.thread.default_router`
    var defaultRouter = "Used for Android + iOS credentials"
    /// `ui.panel.config.thread.set_default_router`
    var setDefaultRouter = "Use router for Android + iOS credentials"
    /// `ui.panel.config.thread.no_routers_otbr_network`
    var noRoutersOtbrNetwork =
        "No border routers were found. Check your border router is configured correctly or reset "
            + "it to factory settings."
    /// `ui.panel.config.thread.add_dataset_from_tlv`
    var addDatasetFromTlv = "Add dataset from TLV"
    /// `ui.panel.config.thread.add_dataset`
    var addDataset = "Add Thread dataset"
    /// `ui.panel.config.thread.add_dataset_label`
    var addDatasetLabel = "Operational dataset TLV"
    /// `ui.panel.config.thread.add_dataset_button`
    var addDatasetButton = "Add dataset"
    /// `ui.panel.config.thread.confirm_reset_border_router`
    var confirmResetBorderRouter = "Reset border router?"
    /// `ui.panel.config.thread.confirm_reset_border_router_text`
    var confirmResetBorderRouterText =
        "Home Assistant will create a new Thread network. Any devices that are currently joined on "
            + "this Home Assistant Thread network will need to be re-joined."
    /// `ui.panel.config.thread.confirm_set_dataset_border_router`
    var confirmSetDatasetBorderRouter = "Reconfigure border router?"
    /// `ui.panel.config.thread.confirm_set_dataset_border_router_text`
    var confirmSetDatasetBorderRouterText =
        "Home Assistant will join an existing Thread network. Any devices that are currently joined "
            + "on this Home Assistant Thread network will need to be re-joined."
    /// `ui.panel.config.thread.otbr_config_failed`
    var otbrConfigFailed = "Failed to configure the border router"
    /// `ui.panel.config.thread.confirm_delete_dataset`: "Delete {name} dataset?"
    var confirmDeleteDataset: (String) -> String = { name in
        "Delete \(name) dataset?"
    }

    /// `ui.panel.config.thread.confirm_delete_dataset_text`
    var confirmDeleteDatasetText = "This network will be removed from Home Assistant."
    /// `ui.panel.config.thread.no_border_routers`
    var noBorderRouters = "No border routers found"
    /// `ui.panel.config.thread.no_preferred_router`
    var noPreferredRouter = "No preferred border router defined"
    /// `ui.panel.config.thread.border_routers`: "{count} border {count, plural,\n  one {router}\n  other {routers}\n}"
    var borderRouters: (Int) -> String = { count in
        "\(count) border \(count == 1 ? "router" : "routers")"
    }

    /// `ui.panel.config.thread.managed_by_home_assistant`
    var managedByHomeAssistant = "Managed by Home Assistant"
    /// `ui.panel.config.thread.operational_dataset`
    var operationalDataset = "Operational dataset"
    /// `ui.panel.config.thread.change_channel`
    var changeChannel = "Change channel"
    /// `ui.panel.config.thread.change_channel_initiated_title`
    var changeChannelInitiatedTitle = "Channel change in progress"
    /// `ui.panel.config.thread.change_channel_initiated_text`
    var changeChannelInitiatedText: (Int) -> String = { delay in
        "The channel change has been initiated and will complete in \(delay) \(delay == 1 ? "minute" : "minutes")."
    }

    /// `ui.panel.config.thread.change_channel_invalid`
    var changeChannelInvalid = "Invalid channel"
    /// `ui.panel.config.thread.change_channel_label`
    var changeChannelLabel = "Channel"
    /// `ui.panel.config.thread.change_channel_multiprotocol_enabled_title`
    var changeChannelMultiprotocolEnabledTitle = "The Thread adapter has multiprotocol enabled"
    /// `ui.panel.config.thread.change_channel_multiprotocol_enabled_text`
    var changeChannelMultiprotocolEnabledText =
        "To change channel when the Thread adapter has multiprotocol enabled, please use the hardware "
            + "settings menu."
    /// `ui.panel.config.thread.change_channel_range`
    var changeChannelRange = "Channel must be in the range 11 to 26"
    /// `ui.panel.config.thread.change_channel_text`
    var changeChannelText =
        "Initiating a channel change for your Home Assistant Thread network should be performed with "
            + "caution. Some Thread devices may not migrate to the new channel automatically and, if the "
            + "new channel is congested, your Thread devices may become intermittently unavailable. Some "
            + "devices may need to be manually re-joined to your Thread network before they show in Home "
            + "Assistant again. This action cannot be reversed (without performing another channel change)."
    /// `ui.panel.config.thread.network_info.title`
    var networkInfoTitle = "Network information"
    /// `ui.panel.config.thread.network_info.description`
    var networkInfoDescription = "View channel and dataset details"
    /// `ui.panel.config.thread.network_info.nav_label`: "Network information for {name}"
    var networkInfoNavLabel: (String) -> String = { name in
        "Network information for \(name)"
    }

    /// `ui.panel.config.thread.network_info.network_name`
    var networkInfoNetworkName = "Network name"
    /// `ui.panel.config.thread.network_info.channel`
    var networkInfoChannel = "Channel"
    /// `ui.panel.config.thread.network_info.pan_id`
    var networkInfoPanId = "PAN ID"
    /// `ui.panel.config.thread.network_info.extended_pan_id`
    var networkInfoExtendedPanId = "Extended PAN ID"
    /// `ui.panel.config.thread.network_info.dataset_id`
    var networkInfoDatasetId = "Dataset ID"
    /// `ui.panel.config.thread.network_info.otbr_url`
    var networkInfoOtbrUrl = "OpenThread border router URL"
    /// `ui.panel.config.thread.network_info.active_dataset_tlvs`
    var networkInfoActiveDatasetTlvs = "Active dataset TLVs"
    /// `ui.panel.config.thread.network_info.loading_otbr`
    var networkInfoLoadingOtbr = "Loading border router details…"
    /// `ui.panel.config.thread.network_info.not_found`
    var networkInfoNotFound = "Network not found"
    /// `ui.panel.config.thread.thread_network_delete_credentials`
    var threadNetworkDeleteCredentials = "Delete Thread network credentials"
    /// `ui.panel.config.thread.thread_network_send_credentials_ha`
    var threadNetworkSendCredentialsHa = "Send credentials to Home Assistant"
    /// `ui.panel.config.thread.thread_network_send_credentials_ha_description`
    var threadNetworkSendCredentialsHaDescription =
        "Import Thread network credentials from your phone to Home Assistant. Use this if you already "
            + "have a Thread network set up through another platform, like Apple Home or Google Home."
    /// `ui.panel.config.thread.thread_network_send_credentials_phone`
    var threadNetworkSendCredentialsPhone = "Send credentials to phone"
    /// `ui.panel.config.thread.thread_network_send_credentials_phone_description`
    var threadNetworkSendCredentialsPhoneDescription =
        "Share your Thread network credentials with your phone, allowing it to directly commission "
            + "new Thread devices onto your network."
    /// `ui.panel.config.thread.thread_network_make_preferred`
    var threadNetworkMakePreferred = "Make preferred network"
    init() {}
}
