import Foundation
import HADashboardPanelsKit

/// The words of the MQTT panel, in English unless the host hands translations in through
/// ``DashboardIntegrationsStrings``. A value with arguments is a function of them, in the order
/// they first appear in the frontend's text.
///
/// The English is the frontend's (`src/translations/en.json`), key by key: a property is named
/// after its key.
struct DashboardMQTTStrings {
    // MARK: `ui.panel.config.mqtt`

    /// `ui.panel.config.mqtt.title`
    var title = "MQTT"
    /// `ui.panel.config.mqtt.option_flow`
    var optionFlow = "MQTT options"
    /// `ui.panel.config.mqtt.option_flow_description`
    var optionFlowDescription = "Set discovery options"
    /// `ui.panel.config.mqtt.config_flow`
    var configFlow = "Connection"
    /// `ui.panel.config.mqtt.config_flow_description`
    var configFlowDescription = "Broker connection settings"
    /// `ui.panel.config.mqtt.not_configured_title`
    var notConfiguredTitle = "MQTT is not set up"
    /// `ui.panel.config.mqtt.not_configured_description`
    var notConfiguredDescription =
        "Connect Home Assistant to an MQTT broker to publish and listen to messages."
    /// `ui.panel.config.mqtt.set_up`
    var setUp = "Set up MQTT"
    /// `ui.panel.config.mqtt.status_online`
    var statusOnline = "Online"
    /// `ui.panel.config.mqtt.status_offline`
    var statusOffline = "Offline"
    /// `ui.panel.config.mqtt.my_network_title`
    var myNetworkTitle = "My network"
    /// `ui.panel.config.mqtt.show_map`
    var showMap = "Show map"
    /// `ui.panel.config.mqtt.devices`: "{count, plural,\n  one {# device}\n  other {# devices}\n}"
    var devices: (Int) -> String = { count in
        "\(count == 1 ? "\(count) device" : "\(count) devices")"
    }

    /// `ui.panel.config.mqtt.device_count`: "{count, plural,\n  one {# device}\n  other {# devices}\n}"
    var deviceCount: (Int) -> String = { count in
        "\(count == 1 ? "\(count) device" : "\(count) devices")"
    }

    /// `ui.panel.config.mqtt.entity_count`: "{count, plural,\n  one {# entity}\n  other {# entities}\n}"
    var entityCount: (Int) -> String = { count in
        "\(count == 1 ? "\(count) entity" : "\(count) entities")"
    }

    /// `ui.panel.config.mqtt.visualization.header`
    var visualizationHeader = "MQTT map"
    /// `ui.panel.config.mqtt.visualization.toggle_tree_layout`
    var visualizationToggleTreeLayout = "Tree view"
    /// `ui.panel.config.mqtt.visualization.show_more_info`
    var visualizationShowMoreInfo = "Show more info"
    /// `ui.panel.config.mqtt.visualization.go_to_device`
    var visualizationGoToDevice = "Go to device"
    /// `ui.panel.config.mqtt.visualization.show_config`
    var visualizationShowConfig = "Show configuration"
    /// `ui.panel.config.mqtt.visualization.not_loaded`
    var visualizationNotLoaded = "MQTT is not loaded."
    /// `ui.panel.config.mqtt.visualization.not_supported`
    var visualizationNotSupported = "This version of Home Assistant does not support the MQTT map yet."
    /// `ui.panel.config.mqtt.visualization.broker`
    var visualizationBroker = "Broker"
    /// `ui.panel.config.mqtt.visualization.connected`
    var visualizationConnected = "Connected"
    /// `ui.panel.config.mqtt.visualization.disconnected`
    var visualizationDisconnected = "Disconnected"
    /// `ui.panel.config.mqtt.visualization.source`
    var visualizationSource = "Source"
    /// `ui.panel.config.mqtt.visualization.source_yaml`
    var visualizationSourceYaml = "YAML"
    /// `ui.panel.config.mqtt.visualization.source_discovery`
    var visualizationSourceDiscovery = "Other discovered"
    /// `ui.panel.config.mqtt.visualization.source_subentries`
    var visualizationSourceSubentries = "Added in the UI"
    /// `ui.panel.config.mqtt.visualization.device`
    var visualizationDevice = "Device"
    /// `ui.panel.config.mqtt.visualization.child_device`
    var visualizationChildDevice = "Child device"
    /// `ui.panel.config.mqtt.visualization.no_linked_device`
    var visualizationNoLinkedDevice = "No linked device"
    /// `ui.panel.config.mqtt.visualization.entity`
    var visualizationEntity = "Entity"
    /// `ui.panel.config.mqtt.visualization.artifact_device_trigger`
    var visualizationArtifactDeviceTrigger = "Device trigger"
    /// `ui.panel.config.mqtt.visualization.artifact_tag`
    var visualizationArtifactTag = "Tag"
    /// `ui.panel.config.mqtt.visualization.subscribe_topic`
    var visualizationSubscribeTopic = "Subscribed topic"
    /// `ui.panel.config.mqtt.visualization.publish_topic`
    var visualizationPublishTopic = "Published topic"
    /// `ui.panel.config.mqtt.visualization.unavailable`
    var visualizationUnavailable = "Unavailable"
    /// `ui.panel.config.mqtt.visualization.version`
    var visualizationVersion = "Version"
    /// `ui.panel.config.mqtt.visualization.topic_count`: "{count, plural,\n  one {# topic}\n  other {# topics}\n}"
    var visualizationTopicCount: (Int) -> String = { count in
        "\(count == 1 ? "\(count) topic" : "\(count) topics")"
    }

    /// `ui.panel.config.mqtt.visualization.select_topic`
    var visualizationSelectTopic = "Select to show live messages"
    /// `ui.panel.config.mqtt.visualization.state`
    var visualizationState = "State"
    /// `ui.panel.config.mqtt.visualization.node_id`
    var visualizationNodeId = "Node ID"
    /// `ui.panel.config.mqtt.visualization.last_received`
    var visualizationLastReceived = "Last received"
    /// `ui.panel.config.mqtt.visualization.last_sent`
    var visualizationLastSent = "Last sent"
    /// `ui.panel.config.mqtt.visualization.config_view.discovery_topic`
    var visualizationConfigViewDiscoveryTopic = "Discovery topic"
    /// `ui.panel.config.mqtt.visualization.config_view.device_discovery_topic`
    var visualizationConfigViewDeviceDiscoveryTopic = "Device discovery topic"
    /// `ui.panel.config.mqtt.visualization.config_view.origin`
    var visualizationConfigViewOrigin = "Origin"
    /// `ui.panel.config.mqtt.visualization.config_view.support`
    var visualizationConfigViewSupport = "Support"
    /// `ui.panel.config.mqtt.visualization.config_view.show_as_yaml`
    var visualizationConfigViewShowAsYaml = "Show as YAML"
    /// `ui.panel.config.mqtt.visualization.config_view.copy_config`
    var visualizationConfigViewCopyConfig = "Copy configuration"
    /// `ui.panel.config.mqtt.visualization.config_view.device_config`
    var visualizationConfigViewDeviceConfig = "Device configuration"
    /// `ui.panel.config.mqtt.visualization.config_view.device_discovery_payload`
    var visualizationConfigViewDeviceDiscoveryPayload = "Device discovery payload"
    /// `ui.panel.config.mqtt.visualization.config_view.discovery_payload`
    var visualizationConfigViewDiscoveryPayload = "Discovery payload"
    /// `ui.panel.config.mqtt.visualization.config_view.entity_config`
    var visualizationConfigViewEntityConfig = "Entity configuration"
    /// `ui.panel.config.mqtt.visualization.config_view.copy_discovery_topic`
    var visualizationConfigViewCopyDiscoveryTopic = "Copy discovery topic"
    /// `ui.panel.config.mqtt.visualization.config_view.no_config`
    var visualizationConfigViewNoConfig = "There is no known configuration for this item."
    /// `ui.panel.config.mqtt.visualization.config_view.no_unique_id`
    var visualizationConfigViewNoUniqueId =
        "The configuration cannot be shown, because this entity has no unique_id in YAML."
    /// `ui.panel.config.mqtt.visualization.config_view.yaml_device`
    var visualizationConfigViewYamlDevice = "This device is set up in the YAML configuration of its entities."
    /// `ui.panel.config.mqtt.visualization.config_view.subentry_device`
    var visualizationConfigViewSubentryDevice = "This device was added in the UI."
    /// `ui.panel.config.mqtt.visualization.config_view.reconfigure_subentry`
    var visualizationConfigViewReconfigureSubentry = "Reconfigure device"
    /// `ui.panel.config.mqtt.visualization.config_view.load_failed`
    var visualizationConfigViewLoadFailed = "The configuration could not be loaded."
    /// `ui.panel.config.mqtt.visualization.topic_view.listening`: "Listening at QoS {qos}"
    var visualizationTopicViewListening: (String) -> String = { qos in
        "Listening at QoS \(qos)"
    }

    /// `ui.panel.config.mqtt.visualization.topic_view.qos`: "QoS {qos}"
    var visualizationTopicViewQos: (String) -> String = { qos in
        "QoS \(qos)"
    }

    /// `ui.panel.config.mqtt.visualization.topic_view.not_listening`
    var visualizationTopicViewNotListening = "Not listening"
    /// `ui.panel.config.mqtt.visualization.topic_view.live`
    var visualizationTopicViewLive = "Live"
    /// `ui.panel.config.mqtt.visualization.topic_view.messages`: "{count, plural,\n  one {# message}\n  other {#
    /// messages}\n}"
    var visualizationTopicViewMessages: (Int) -> String = { count in
        "\(count == 1 ? "\(count) message" : "\(count) messages")"
    }

    /// `ui.panel.config.mqtt.visualization.topic_view.no_messages`
    var visualizationTopicViewNoMessages = "No messages received yet. New messages show up here live."
    /// `ui.panel.config.mqtt.visualization.topic_view.no_messages_sent`
    var visualizationTopicViewNoMessagesSent = "No messages sent yet. New messages show up here live."
    /// `ui.panel.config.mqtt.visualization.topic_view.retained`
    var visualizationTopicViewRetained = "Retained"
    /// `ui.panel.config.mqtt.visualization.topic_view.payload`
    var visualizationTopicViewPayload = "Payload"
    /// `ui.panel.config.mqtt.visualization.topic_view.pretty_print`
    var visualizationTopicViewPrettyPrint = "Format JSON"
    /// `ui.panel.config.mqtt.visualization.topic_view.copy_payload`
    var visualizationTopicViewCopyPayload = "Copy payload"
    /// `ui.panel.config.mqtt.visualization.topic_view.changes`
    var visualizationTopicViewChanges = "Changes from the previous message"
    /// `ui.panel.config.mqtt.visualization.topic_view.no_previous`
    var visualizationTopicViewNoPrevious = "There is no previous message to compare with."
    /// `ui.panel.config.mqtt.visualization.topic_view.unchanged`
    var visualizationTopicViewUnchanged = "The payload did not change."
    /// `ui.panel.config.mqtt.visualization.topic_view.change_added`
    var visualizationTopicViewChangeAdded = "Added"
    /// `ui.panel.config.mqtt.visualization.topic_view.change_removed`
    var visualizationTopicViewChangeRemoved = "Removed"
    /// `ui.panel.config.mqtt.visualization.topic_view.change_changed`
    var visualizationTopicViewChangeChanged = "Changed"
    /// `ui.panel.config.mqtt.visualization.topic_view.change_previous`
    var visualizationTopicViewChangePrevious = "Previous"
    /// `ui.panel.config.mqtt.visualization.topic_view.change_current`
    var visualizationTopicViewChangeCurrent = "Current"
    /// `ui.panel.config.mqtt.description_publish`
    var descriptionPublish = "Publish a packet"
    /// `ui.panel.config.mqtt.topic`
    var topic = "Topic"
    /// `ui.panel.config.mqtt.payload`
    var payload = "Payload (template allowed)"
    /// `ui.panel.config.mqtt.publish`
    var publish = "Publish"
    /// `ui.panel.config.mqtt.description_listen`
    var descriptionListen = "Listen to a topic"
    /// `ui.panel.config.mqtt.json_formatting`
    var jsonFormatting = "Format JSON content"
    /// `ui.panel.config.mqtt.listening_to`
    var listeningTo = "Listening to"
    /// `ui.panel.config.mqtt.subscribe_to`
    var subscribeTo = "Topic to subscribe to"
    /// `ui.panel.config.mqtt.start_listening`
    var startListening = "Start listening"
    /// `ui.panel.config.mqtt.stop_listening`
    var stopListening = "Stop listening"
    /// `ui.panel.config.mqtt.message_received`: "Message {id} received on {topic} at {time}:"
    var messageReceived: (String, String, String) -> String = { id, topic, time in
        "Message \(id) received on \(topic) at \(time):"
    }

    /// `ui.panel.config.mqtt.qos`
    var qos = "QoS"
    /// `ui.panel.config.mqtt.retain`
    var retain = "Retain"

    // MARK: `ui.dialogs.mqtt_device_debug_info`

    /// `ui.dialogs.mqtt_device_debug_info.title`: "{device} debug info"
    var debugInfoTitle: (String) -> String = { device in
        "\(device) debug info"
    }

    /// `ui.dialogs.mqtt_device_debug_info.deserialize`
    var debugInfoDeserialize = "Attempt to parse MQTT messages as JSON"
    /// `ui.dialogs.mqtt_device_debug_info.entities`
    var debugInfoEntities = "Entities"
    /// `ui.dialogs.mqtt_device_debug_info.no_entity_debug_info`
    var debugInfoNoEntityDebugInfo = "No entity debug info"
    /// `ui.dialogs.mqtt_device_debug_info.no_trigger_debug_info`
    var debugInfoNoTriggerDebugInfo = "No trigger debug info"
    /// `ui.dialogs.mqtt_device_debug_info.payload_display`
    var debugInfoPayloadDisplay = "Payload display"
    /// `ui.dialogs.mqtt_device_debug_info.recent_messages`
    var debugInfoRecentMessages: (Int) -> String = { n in
        "\(n) most recently received \(n == 1 ? "message" : "messages")"
    }

    /// `ui.dialogs.mqtt_device_debug_info.recent_tx_messages`
    var debugInfoRecentTxMessages: (Int) -> String = { n in
        "\(n) most recently transmitted \(n == 1 ? "message" : "messages")"
    }

    /// `ui.dialogs.mqtt_device_debug_info.show_as_yaml`
    var debugInfoShowAsYaml = "Show as YAML"
    /// `ui.dialogs.mqtt_device_debug_info.triggers`
    var debugInfoTriggers = "Triggers"
    init() {}
}
