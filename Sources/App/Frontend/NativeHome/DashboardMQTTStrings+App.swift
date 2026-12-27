import HADashboardPanelsKit
import Shared

extension DashboardMQTTStrings {
    /// The MQTT panel's words in the user's language, from the app's translations.
    static var app: DashboardMQTTStrings {
        var strings = DashboardMQTTStrings()
        strings.title = FrontendStrings.uiPanelConfigMqttTitle
        strings.optionFlow = FrontendStrings.uiPanelConfigMqttOptionFlow
        strings.optionFlowDescription = FrontendStrings.uiPanelConfigMqttOptionFlowDescription
        strings.configFlow = FrontendStrings.uiPanelConfigMqttConfigFlow
        strings.configFlowDescription = FrontendStrings.uiPanelConfigMqttConfigFlowDescription
        strings.notConfiguredTitle = FrontendStrings.uiPanelConfigMqttNotConfiguredTitle
        strings.notConfiguredDescription = FrontendStrings.uiPanelConfigMqttNotConfiguredDescription
        strings.setUp = FrontendStrings.uiPanelConfigMqttSetUp
        strings.statusOnline = FrontendStrings.uiPanelConfigMqttStatusOnline
        strings.statusOffline = FrontendStrings.uiPanelConfigMqttStatusOffline
        strings.myNetworkTitle = FrontendStrings.uiPanelConfigMqttMyNetworkTitle
        strings.showMap = FrontendStrings.uiPanelConfigMqttShowMap
        strings.devices = { FrontendStrings.format(FrontendStrings.uiPanelConfigMqttDevices, ["count": $0]) }
        strings.deviceCount = { FrontendStrings.format(FrontendStrings.uiPanelConfigMqttDeviceCount, ["count": $0]) }
        strings.entityCount = { FrontendStrings.format(FrontendStrings.uiPanelConfigMqttEntityCount, ["count": $0]) }
        strings.visualizationHeader = FrontendStrings.uiPanelConfigMqttVisualizationHeader
        strings.visualizationToggleTreeLayout = FrontendStrings.uiPanelConfigMqttVisualizationToggleTreeLayout
        strings.visualizationShowMoreInfo = FrontendStrings.uiPanelConfigMqttVisualizationShowMoreInfo
        strings.visualizationGoToDevice = FrontendStrings.uiPanelConfigMqttVisualizationGoToDevice
        strings.visualizationShowConfig = FrontendStrings.uiPanelConfigMqttVisualizationShowConfig
        strings.visualizationNotLoaded = FrontendStrings.uiPanelConfigMqttVisualizationNotLoaded
        strings.visualizationNotSupported = FrontendStrings.uiPanelConfigMqttVisualizationNotSupported
        strings.visualizationBroker = FrontendStrings.uiPanelConfigMqttVisualizationBroker
        strings.visualizationConnected = FrontendStrings.uiPanelConfigMqttVisualizationConnected
        strings.visualizationDisconnected = FrontendStrings.uiPanelConfigMqttVisualizationDisconnected
        strings.visualizationSource = FrontendStrings.uiPanelConfigMqttVisualizationSource
        strings.visualizationSourceYaml = FrontendStrings.uiPanelConfigMqttVisualizationSourceYaml
        strings.visualizationSourceDiscovery = FrontendStrings.uiPanelConfigMqttVisualizationSourceDiscovery
        strings.visualizationSourceSubentries = FrontendStrings.uiPanelConfigMqttVisualizationSourceSubentries
        strings.visualizationDevice = FrontendStrings.uiPanelConfigMqttVisualizationDevice
        strings.visualizationChildDevice = FrontendStrings.uiPanelConfigMqttVisualizationChildDevice
        strings.visualizationNoLinkedDevice = FrontendStrings.uiPanelConfigMqttVisualizationNoLinkedDevice
        strings.visualizationEntity = FrontendStrings.uiPanelConfigMqttVisualizationEntity
        strings.visualizationArtifactDeviceTrigger = FrontendStrings.uiPanelConfigMqttVisualizationArtifactDeviceTrigger
        strings.visualizationArtifactTag = FrontendStrings.uiPanelConfigMqttVisualizationArtifactTag
        strings.visualizationSubscribeTopic = FrontendStrings.uiPanelConfigMqttVisualizationSubscribeTopic
        strings.visualizationPublishTopic = FrontendStrings.uiPanelConfigMqttVisualizationPublishTopic
        strings.visualizationUnavailable = FrontendStrings.uiPanelConfigMqttVisualizationUnavailable
        strings.visualizationVersion = FrontendStrings.uiPanelConfigMqttVisualizationVersion
        strings.visualizationTopicCount = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMqttVisualizationTopicCount,
            ["count": $0]
        ) }
        strings.visualizationSelectTopic = FrontendStrings.uiPanelConfigMqttVisualizationSelectTopic
        strings.visualizationState = FrontendStrings.uiPanelConfigMqttVisualizationState
        strings.visualizationNodeId = FrontendStrings.uiPanelConfigMqttVisualizationNodeId
        strings.visualizationLastReceived = FrontendStrings.uiPanelConfigMqttVisualizationLastReceived
        strings.visualizationLastSent = FrontendStrings.uiPanelConfigMqttVisualizationLastSent
        strings.visualizationConfigViewDiscoveryTopic = FrontendStrings
            .uiPanelConfigMqttVisualizationConfigViewDiscoveryTopic
        strings.visualizationConfigViewDeviceDiscoveryTopic = FrontendStrings
            .uiPanelConfigMqttVisualizationConfigViewDeviceDiscoveryTopic
        strings.visualizationConfigViewOrigin = FrontendStrings.uiPanelConfigMqttVisualizationConfigViewOrigin
        strings.visualizationConfigViewSupport = FrontendStrings.uiPanelConfigMqttVisualizationConfigViewSupport
        strings.visualizationConfigViewShowAsYaml = FrontendStrings.uiPanelConfigMqttVisualizationConfigViewShowAsYaml
        strings.visualizationConfigViewCopyConfig = FrontendStrings.uiPanelConfigMqttVisualizationConfigViewCopyConfig
        strings.visualizationConfigViewDeviceConfig = FrontendStrings
            .uiPanelConfigMqttVisualizationConfigViewDeviceConfig
        strings.visualizationConfigViewDeviceDiscoveryPayload = FrontendStrings
            .uiPanelConfigMqttVisualizationConfigViewDeviceDiscoveryPayload
        strings.visualizationConfigViewDiscoveryPayload = FrontendStrings
            .uiPanelConfigMqttVisualizationConfigViewDiscoveryPayload
        strings.visualizationConfigViewEntityConfig = FrontendStrings
            .uiPanelConfigMqttVisualizationConfigViewEntityConfig
        strings.visualizationConfigViewCopyDiscoveryTopic = FrontendStrings
            .uiPanelConfigMqttVisualizationConfigViewCopyDiscoveryTopic
        strings.visualizationConfigViewNoConfig = FrontendStrings.uiPanelConfigMqttVisualizationConfigViewNoConfig
        strings.visualizationConfigViewNoUniqueId = FrontendStrings.uiPanelConfigMqttVisualizationConfigViewNoUniqueId
        strings.visualizationConfigViewYamlDevice = FrontendStrings.uiPanelConfigMqttVisualizationConfigViewYamlDevice
        strings.visualizationConfigViewSubentryDevice = FrontendStrings
            .uiPanelConfigMqttVisualizationConfigViewSubentryDevice
        strings.visualizationConfigViewReconfigureSubentry = FrontendStrings
            .uiPanelConfigMqttVisualizationConfigViewReconfigureSubentry
        strings.visualizationConfigViewLoadFailed = FrontendStrings.uiPanelConfigMqttVisualizationConfigViewLoadFailed
        strings.visualizationTopicViewListening = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMqttVisualizationTopicViewListening,
            ["qos": $0]
        ) }
        strings.visualizationTopicViewQos = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMqttVisualizationTopicViewQos,
            ["qos": $0]
        ) }
        strings.visualizationTopicViewNotListening = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewNotListening
        strings.visualizationTopicViewLive = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewLive
        strings.visualizationTopicViewMessages = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMqttVisualizationTopicViewMessages,
            ["count": $0]
        ) }
        strings.visualizationTopicViewNoMessages = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewNoMessages
        strings.visualizationTopicViewNoMessagesSent = FrontendStrings
            .uiPanelConfigMqttVisualizationTopicViewNoMessagesSent
        strings.visualizationTopicViewRetained = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewRetained
        strings.visualizationTopicViewPayload = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewPayload
        strings.visualizationTopicViewPrettyPrint = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewPrettyPrint
        strings.visualizationTopicViewCopyPayload = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewCopyPayload
        strings.visualizationTopicViewChanges = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewChanges
        strings.visualizationTopicViewNoPrevious = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewNoPrevious
        strings.visualizationTopicViewUnchanged = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewUnchanged
        strings.visualizationTopicViewChangeAdded = FrontendStrings.uiPanelConfigMqttVisualizationTopicViewChangeAdded
        strings.visualizationTopicViewChangeRemoved = FrontendStrings
            .uiPanelConfigMqttVisualizationTopicViewChangeRemoved
        strings.visualizationTopicViewChangeChanged = FrontendStrings
            .uiPanelConfigMqttVisualizationTopicViewChangeChanged
        strings.visualizationTopicViewChangePrevious = FrontendStrings
            .uiPanelConfigMqttVisualizationTopicViewChangePrevious
        strings.visualizationTopicViewChangeCurrent = FrontendStrings
            .uiPanelConfigMqttVisualizationTopicViewChangeCurrent
        strings.descriptionPublish = FrontendStrings.uiPanelConfigMqttDescriptionPublish
        strings.topic = FrontendStrings.uiPanelConfigMqttTopic
        strings.payload = FrontendStrings.uiPanelConfigMqttPayload
        strings.publish = FrontendStrings.uiPanelConfigMqttPublish
        strings.descriptionListen = FrontendStrings.uiPanelConfigMqttDescriptionListen
        strings.jsonFormatting = FrontendStrings.uiPanelConfigMqttJsonFormatting
        strings.listeningTo = FrontendStrings.uiPanelConfigMqttListeningTo
        strings.subscribeTo = FrontendStrings.uiPanelConfigMqttSubscribeTo
        strings.startListening = FrontendStrings.uiPanelConfigMqttStartListening
        strings.stopListening = FrontendStrings.uiPanelConfigMqttStopListening
        strings.messageReceived = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigMqttMessageReceived,
            ["id": $0, "topic": $1, "time": $2]
        ) }
        strings.qos = FrontendStrings.uiPanelConfigMqttQos
        strings.retain = FrontendStrings.uiPanelConfigMqttRetain
        strings.debugInfoTitle = { FrontendStrings.format(
            FrontendStrings.uiDialogsMqttDeviceDebugInfoTitle,
            ["device": $0]
        ) }
        strings.debugInfoDeserialize = FrontendStrings.uiDialogsMqttDeviceDebugInfoDeserialize
        strings.debugInfoEntities = FrontendStrings.uiDialogsMqttDeviceDebugInfoEntities
        strings.debugInfoNoEntityDebugInfo = FrontendStrings.uiDialogsMqttDeviceDebugInfoNoEntityDebugInfo
        strings.debugInfoNoTriggerDebugInfo = FrontendStrings.uiDialogsMqttDeviceDebugInfoNoTriggerDebugInfo
        strings.debugInfoPayloadDisplay = FrontendStrings.uiDialogsMqttDeviceDebugInfoPayloadDisplay
        strings.debugInfoRecentMessages = { FrontendStrings.format(
            FrontendStrings.uiDialogsMqttDeviceDebugInfoRecentMessages,
            ["n": $0]
        ) }
        strings.debugInfoRecentTxMessages = { FrontendStrings.format(
            FrontendStrings.uiDialogsMqttDeviceDebugInfoRecentTxMessages,
            ["n": $0]
        ) }
        strings.debugInfoShowAsYaml = FrontendStrings.uiDialogsMqttDeviceDebugInfoShowAsYaml
        strings.debugInfoTriggers = FrontendStrings.uiDialogsMqttDeviceDebugInfoTriggers
        return strings
    }
}
