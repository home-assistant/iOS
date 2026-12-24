import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The MQTT panel's words in the app's language: in English each is
/// the kit's own, whatever it names or counts, so nothing the pages say changes with the
/// translation's wiring.
///
/// Generated with the translation (`integrations-gen/gen.py`) from the kit's declarations.
@MainActor
struct DashboardMQTTStringsAppTests {
    private static let app = DashboardMQTTStrings.app
    private static let kit = DashboardMQTTStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardMQTTStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardMQTTStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardMQTTStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    private func same<First, Second, Third>(
        _ word: KeyPath<DashboardMQTTStrings, (First, Second, Third) -> String>,
        _ values: (First, Second, Third),
        _ name: String
    ) {
        let app = Self.app[keyPath: word](values.0, values.1, values.2)
        #expect(app == Self.kit[keyPath: word](values.0, values.1, values.2), "\(name) of \(values)")
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.title, "title")
        same(\.optionFlow, "optionFlow")
        same(\.optionFlowDescription, "optionFlowDescription")
        same(\.configFlow, "configFlow")
        same(\.configFlowDescription, "configFlowDescription")
        same(\.notConfiguredTitle, "notConfiguredTitle")
        same(\.notConfiguredDescription, "notConfiguredDescription")
        same(\.setUp, "setUp")
        same(\.statusOnline, "statusOnline")
        same(\.statusOffline, "statusOffline")
        same(\.myNetworkTitle, "myNetworkTitle")
        same(\.showMap, "showMap")
        same(\.devices, 0, "devices")
        same(\.devices, 1, "devices")
        same(\.devices, 2, "devices")
        same(\.devices, 7, "devices")
        same(\.deviceCount, 0, "deviceCount")
        same(\.deviceCount, 1, "deviceCount")
        same(\.deviceCount, 2, "deviceCount")
        same(\.deviceCount, 7, "deviceCount")
        same(\.entityCount, 0, "entityCount")
        same(\.entityCount, 1, "entityCount")
        same(\.entityCount, 2, "entityCount")
        same(\.entityCount, 7, "entityCount")
        same(\.visualizationHeader, "visualizationHeader")
        same(\.visualizationToggleTreeLayout, "visualizationToggleTreeLayout")
        same(\.visualizationShowMoreInfo, "visualizationShowMoreInfo")
        same(\.visualizationGoToDevice, "visualizationGoToDevice")
        same(\.visualizationShowConfig, "visualizationShowConfig")
        same(\.visualizationNotLoaded, "visualizationNotLoaded")
        same(\.visualizationNotSupported, "visualizationNotSupported")
        same(\.visualizationBroker, "visualizationBroker")
        same(\.visualizationConnected, "visualizationConnected")
        same(\.visualizationDisconnected, "visualizationDisconnected")
        same(\.visualizationSource, "visualizationSource")
        same(\.visualizationSourceYaml, "visualizationSourceYaml")
        same(\.visualizationSourceDiscovery, "visualizationSourceDiscovery")
        same(\.visualizationSourceSubentries, "visualizationSourceSubentries")
        same(\.visualizationDevice, "visualizationDevice")
        same(\.visualizationChildDevice, "visualizationChildDevice")
        same(\.visualizationNoLinkedDevice, "visualizationNoLinkedDevice")
        same(\.visualizationEntity, "visualizationEntity")
        same(\.visualizationArtifactDeviceTrigger, "visualizationArtifactDeviceTrigger")
        same(\.visualizationArtifactTag, "visualizationArtifactTag")
        same(\.visualizationSubscribeTopic, "visualizationSubscribeTopic")
    }

    @Test func theWordsAreTheKitsInEnglish2() {
        same(\.visualizationPublishTopic, "visualizationPublishTopic")
        same(\.visualizationUnavailable, "visualizationUnavailable")
        same(\.visualizationVersion, "visualizationVersion")
        same(\.visualizationTopicCount, 0, "visualizationTopicCount")
        same(\.visualizationTopicCount, 1, "visualizationTopicCount")
        same(\.visualizationTopicCount, 2, "visualizationTopicCount")
        same(\.visualizationTopicCount, 7, "visualizationTopicCount")
        same(\.visualizationSelectTopic, "visualizationSelectTopic")
        same(\.visualizationState, "visualizationState")
        same(\.visualizationNodeId, "visualizationNodeId")
        same(\.visualizationLastReceived, "visualizationLastReceived")
        same(\.visualizationLastSent, "visualizationLastSent")
        same(\.visualizationConfigViewDiscoveryTopic, "visualizationConfigViewDiscoveryTopic")
        same(\.visualizationConfigViewDeviceDiscoveryTopic, "visualizationConfigViewDeviceDiscoveryTopic")
        same(\.visualizationConfigViewOrigin, "visualizationConfigViewOrigin")
        same(\.visualizationConfigViewSupport, "visualizationConfigViewSupport")
        same(\.visualizationConfigViewShowAsYaml, "visualizationConfigViewShowAsYaml")
        same(\.visualizationConfigViewCopyConfig, "visualizationConfigViewCopyConfig")
        same(\.visualizationConfigViewDeviceConfig, "visualizationConfigViewDeviceConfig")
        same(\.visualizationConfigViewDeviceDiscoveryPayload, "visualizationConfigViewDeviceDiscoveryPayload")
        same(\.visualizationConfigViewDiscoveryPayload, "visualizationConfigViewDiscoveryPayload")
        same(\.visualizationConfigViewEntityConfig, "visualizationConfigViewEntityConfig")
        same(\.visualizationConfigViewCopyDiscoveryTopic, "visualizationConfigViewCopyDiscoveryTopic")
        same(\.visualizationConfigViewNoConfig, "visualizationConfigViewNoConfig")
        same(\.visualizationConfigViewNoUniqueId, "visualizationConfigViewNoUniqueId")
        same(\.visualizationConfigViewYamlDevice, "visualizationConfigViewYamlDevice")
        same(\.visualizationConfigViewSubentryDevice, "visualizationConfigViewSubentryDevice")
        same(\.visualizationConfigViewReconfigureSubentry, "visualizationConfigViewReconfigureSubentry")
        same(\.visualizationConfigViewLoadFailed, "visualizationConfigViewLoadFailed")
        same(\.visualizationTopicViewListening, "Alpha", "visualizationTopicViewListening")
        same(\.visualizationTopicViewQos, "Alpha", "visualizationTopicViewQos")
        same(\.visualizationTopicViewNotListening, "visualizationTopicViewNotListening")
        same(\.visualizationTopicViewLive, "visualizationTopicViewLive")
        same(\.visualizationTopicViewMessages, 0, "visualizationTopicViewMessages")
        same(\.visualizationTopicViewMessages, 1, "visualizationTopicViewMessages")
        same(\.visualizationTopicViewMessages, 2, "visualizationTopicViewMessages")
        same(\.visualizationTopicViewMessages, 7, "visualizationTopicViewMessages")
        same(\.visualizationTopicViewNoMessages, "visualizationTopicViewNoMessages")
        same(\.visualizationTopicViewNoMessagesSent, "visualizationTopicViewNoMessagesSent")
        same(\.visualizationTopicViewRetained, "visualizationTopicViewRetained")
        same(\.visualizationTopicViewPayload, "visualizationTopicViewPayload")
        same(\.visualizationTopicViewPrettyPrint, "visualizationTopicViewPrettyPrint")
        same(\.visualizationTopicViewCopyPayload, "visualizationTopicViewCopyPayload")
        same(\.visualizationTopicViewChanges, "visualizationTopicViewChanges")
        same(\.visualizationTopicViewNoPrevious, "visualizationTopicViewNoPrevious")
    }

    @Test func theWordsAreTheKitsInEnglish3() {
        same(\.visualizationTopicViewUnchanged, "visualizationTopicViewUnchanged")
        same(\.visualizationTopicViewChangeAdded, "visualizationTopicViewChangeAdded")
        same(\.visualizationTopicViewChangeRemoved, "visualizationTopicViewChangeRemoved")
        same(\.visualizationTopicViewChangeChanged, "visualizationTopicViewChangeChanged")
        same(\.visualizationTopicViewChangePrevious, "visualizationTopicViewChangePrevious")
        same(\.visualizationTopicViewChangeCurrent, "visualizationTopicViewChangeCurrent")
        same(\.descriptionPublish, "descriptionPublish")
        same(\.topic, "topic")
        same(\.payload, "payload")
        same(\.publish, "publish")
        same(\.descriptionListen, "descriptionListen")
        same(\.jsonFormatting, "jsonFormatting")
        same(\.listeningTo, "listeningTo")
        same(\.subscribeTo, "subscribeTo")
        same(\.startListening, "startListening")
        same(\.stopListening, "stopListening")
        same(\.messageReceived, ("Alpha", "Beta", "Gamma"), "messageReceived")
        same(\.qos, "qos")
        same(\.retain, "retain")
        same(\.debugInfoTitle, "Alpha", "debugInfoTitle")
        same(\.debugInfoDeserialize, "debugInfoDeserialize")
        same(\.debugInfoEntities, "debugInfoEntities")
        same(\.debugInfoNoEntityDebugInfo, "debugInfoNoEntityDebugInfo")
        same(\.debugInfoNoTriggerDebugInfo, "debugInfoNoTriggerDebugInfo")
        same(\.debugInfoPayloadDisplay, "debugInfoPayloadDisplay")
        same(\.debugInfoRecentMessages, 0, "debugInfoRecentMessages")
        same(\.debugInfoRecentMessages, 1, "debugInfoRecentMessages")
        same(\.debugInfoRecentMessages, 2, "debugInfoRecentMessages")
        same(\.debugInfoRecentMessages, 7, "debugInfoRecentMessages")
        same(\.debugInfoRecentTxMessages, 0, "debugInfoRecentTxMessages")
        same(\.debugInfoRecentTxMessages, 1, "debugInfoRecentTxMessages")
        same(\.debugInfoRecentTxMessages, 2, "debugInfoRecentTxMessages")
        same(\.debugInfoRecentTxMessages, 7, "debugInfoRecentTxMessages")
        same(\.debugInfoShowAsYaml, "debugInfoShowAsYaml")
        same(\.debugInfoTriggers, "debugInfoTriggers")
    }
}
