import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.Mqtt

extension DashboardMQTTStrings {
    /// The MQTT panel's words in the user's language, from the app's translations.
    static var app: DashboardMQTTStrings {
        var strings = DashboardMQTTStrings()
        strings.title = Words.title
        strings.optionFlow = Words.optionFlow
        strings.optionFlowDescription = Words.optionFlowDescription
        strings.configFlow = Words.configFlow
        strings.configFlowDescription = Words.configFlowDescription
        strings.notConfiguredTitle = Words.notConfiguredTitle
        strings.notConfiguredDescription = Words.notConfiguredDescription
        strings.setUp = Words.setUp
        strings.statusOnline = Words.statusOnline
        strings.statusOffline = Words.statusOffline
        strings.myNetworkTitle = Words.myNetworkTitle
        strings.showMap = Words.showMap
        strings.devices = { $0 == 1 ? Words.Devices.one($0) : Words.Devices.other($0) }
        strings.deviceCount = { $0 == 1 ? Words.DeviceCount.one($0) : Words.DeviceCount.other($0) }
        strings.entityCount = { $0 == 1 ? Words.EntityCount.one($0) : Words.EntityCount.other($0) }
        strings.visualizationHeader = Words.visualizationHeader
        strings.visualizationToggleTreeLayout = Words.visualizationToggleTreeLayout
        strings.visualizationShowMoreInfo = Words.visualizationShowMoreInfo
        strings.visualizationGoToDevice = Words.visualizationGoToDevice
        strings.visualizationShowConfig = Words.visualizationShowConfig
        strings.visualizationNotLoaded = Words.visualizationNotLoaded
        strings.visualizationNotSupported = Words.visualizationNotSupported
        strings.visualizationBroker = Words.visualizationBroker
        strings.visualizationConnected = Words.visualizationConnected
        strings.visualizationDisconnected = Words.visualizationDisconnected
        strings.visualizationSource = Words.visualizationSource
        strings.visualizationSourceYaml = Words.visualizationSourceYaml
        strings.visualizationSourceDiscovery = Words.visualizationSourceDiscovery
        strings.visualizationSourceSubentries = Words.visualizationSourceSubentries
        strings.visualizationDevice = Words.visualizationDevice
        strings.visualizationChildDevice = Words.visualizationChildDevice
        strings.visualizationNoLinkedDevice = Words.visualizationNoLinkedDevice
        strings.visualizationEntity = Words.visualizationEntity
        strings.visualizationArtifactDeviceTrigger = Words.visualizationArtifactDeviceTrigger
        strings.visualizationArtifactTag = Words.visualizationArtifactTag
        strings.visualizationSubscribeTopic = Words.visualizationSubscribeTopic
        strings.visualizationPublishTopic = Words.visualizationPublishTopic
        strings.visualizationUnavailable = Words.visualizationUnavailable
        strings.visualizationVersion = Words.visualizationVersion
        strings.visualizationTopicCount = { a0 in
            a0 == 1
                ? Words.VisualizationTopicCount.one(a0)
                : Words.VisualizationTopicCount.other(a0)
        }
        strings.visualizationSelectTopic = Words.visualizationSelectTopic
        strings.visualizationState = Words.visualizationState
        strings.visualizationNodeId = Words.visualizationNodeId
        strings.visualizationLastReceived = Words.visualizationLastReceived
        strings.visualizationLastSent = Words.visualizationLastSent
        strings.visualizationConfigViewDiscoveryTopic = Words.visualizationConfigViewDiscoveryTopic
        strings.visualizationConfigViewDeviceDiscoveryTopic = Words.visualizationConfigViewDeviceDiscoveryTopic
        strings.visualizationConfigViewOrigin = Words.visualizationConfigViewOrigin
        strings.visualizationConfigViewSupport = Words.visualizationConfigViewSupport
        strings.visualizationConfigViewShowAsYaml = Words.visualizationConfigViewShowAsYaml
        strings.visualizationConfigViewCopyConfig = Words.visualizationConfigViewCopyConfig
        strings.visualizationConfigViewDeviceConfig = Words.visualizationConfigViewDeviceConfig
        strings.visualizationConfigViewDeviceDiscoveryPayload = Words.visualizationConfigViewDeviceDiscoveryPayload
        strings.visualizationConfigViewDiscoveryPayload = Words.visualizationConfigViewDiscoveryPayload
        strings.visualizationConfigViewEntityConfig = Words.visualizationConfigViewEntityConfig
        strings.visualizationConfigViewCopyDiscoveryTopic = Words.visualizationConfigViewCopyDiscoveryTopic
        strings.visualizationConfigViewNoConfig = Words.visualizationConfigViewNoConfig
        strings.visualizationConfigViewNoUniqueId = Words.visualizationConfigViewNoUniqueId
        strings.visualizationConfigViewYamlDevice = Words.visualizationConfigViewYamlDevice
        strings.visualizationConfigViewSubentryDevice = Words.visualizationConfigViewSubentryDevice
        strings.visualizationConfigViewReconfigureSubentry = Words.visualizationConfigViewReconfigureSubentry
        strings.visualizationConfigViewLoadFailed = Words.visualizationConfigViewLoadFailed
        strings.visualizationTopicViewListening = { Words.visualizationTopicViewListening($0) }
        strings.visualizationTopicViewQos = { Words.visualizationTopicViewQos($0) }
        strings.visualizationTopicViewNotListening = Words.visualizationTopicViewNotListening
        strings.visualizationTopicViewLive = Words.visualizationTopicViewLive
        strings.visualizationTopicViewMessages = { a0 in
            a0 == 1
                ? Words.VisualizationTopicViewMessages.one(a0)
                : Words.VisualizationTopicViewMessages.other(a0)
        }
        strings.visualizationTopicViewNoMessages = Words.visualizationTopicViewNoMessages
        strings.visualizationTopicViewNoMessagesSent = Words.visualizationTopicViewNoMessagesSent
        strings.visualizationTopicViewRetained = Words.visualizationTopicViewRetained
        strings.visualizationTopicViewPayload = Words.visualizationTopicViewPayload
        strings.visualizationTopicViewPrettyPrint = Words.visualizationTopicViewPrettyPrint
        strings.visualizationTopicViewCopyPayload = Words.visualizationTopicViewCopyPayload
        strings.visualizationTopicViewChanges = Words.visualizationTopicViewChanges
        strings.visualizationTopicViewNoPrevious = Words.visualizationTopicViewNoPrevious
        strings.visualizationTopicViewUnchanged = Words.visualizationTopicViewUnchanged
        strings.visualizationTopicViewChangeAdded = Words.visualizationTopicViewChangeAdded
        strings.visualizationTopicViewChangeRemoved = Words.visualizationTopicViewChangeRemoved
        strings.visualizationTopicViewChangeChanged = Words.visualizationTopicViewChangeChanged
        strings.visualizationTopicViewChangePrevious = Words.visualizationTopicViewChangePrevious
        strings.visualizationTopicViewChangeCurrent = Words.visualizationTopicViewChangeCurrent
        strings.descriptionPublish = Words.descriptionPublish
        strings.topic = Words.topic
        strings.payload = Words.payload
        strings.publish = Words.publish
        strings.descriptionListen = Words.descriptionListen
        strings.jsonFormatting = Words.jsonFormatting
        strings.listeningTo = Words.listeningTo
        strings.subscribeTo = Words.subscribeTo
        strings.startListening = Words.startListening
        strings.stopListening = Words.stopListening
        strings.messageReceived = { Words.messageReceived($0, $1, $2) }
        strings.qos = Words.qos
        strings.retain = Words.retain
        strings.debugInfoTitle = { Words.debugInfoTitle($0) }
        strings.debugInfoDeserialize = Words.debugInfoDeserialize
        strings.debugInfoEntities = Words.debugInfoEntities
        strings.debugInfoNoEntityDebugInfo = Words.debugInfoNoEntityDebugInfo
        strings.debugInfoNoTriggerDebugInfo = Words.debugInfoNoTriggerDebugInfo
        strings.debugInfoPayloadDisplay = Words.debugInfoPayloadDisplay
        strings.debugInfoRecentMessages = { a0 in
            a0 == 1
                ? Words.DebugInfoRecentMessages.one(a0)
                : Words.DebugInfoRecentMessages.other(a0)
        }
        strings.debugInfoRecentTxMessages = { a0 in
            a0 == 1
                ? Words.DebugInfoRecentTxMessages.one(a0)
                : Words.DebugInfoRecentTxMessages.other(a0)
        }
        strings.debugInfoShowAsYaml = Words.debugInfoShowAsYaml
        strings.debugInfoTriggers = Words.debugInfoTriggers
        return strings
    }
}
