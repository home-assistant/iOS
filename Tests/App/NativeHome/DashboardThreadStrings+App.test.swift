import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The Thread panel's words in the app's language: in English each is
/// the kit's own, whatever it names or counts, so nothing the pages say changes with the
/// translation's wiring.
///
/// Generated with the translation (`integrations-gen/gen.py`) from the kit's declarations.
@MainActor
struct DashboardThreadStringsAppTests {
    private static let app = DashboardThreadStrings.app
    private static let kit = DashboardThreadStrings()

    // The words are read through key paths: the struct is large, and a test that copied it for
    // every word would need more stack than a test's thread has.
    private func same(_ word: KeyPath<DashboardThreadStrings, String>, _ name: String) {
        #expect(Self.app[keyPath: word] == Self.kit[keyPath: word], "\(name)")
    }

    private func same<Value>(
        _ word: KeyPath<DashboardThreadStrings, (Value) -> String>,
        _ value: Value,
        _ name: String
    ) {
        #expect(Self.app[keyPath: word](value) == Self.kit[keyPath: word](value), "\(name) of \(value)")
    }

    private func same<First, Second>(
        _ word: KeyPath<DashboardThreadStrings, (First, Second) -> String>,
        _ first: First,
        _ second: Second,
        _ name: String
    ) {
        let app = Self.app[keyPath: word](first, second)
        #expect(app == Self.kit[keyPath: word](first, second), "\(name) of \(first), \(second)")
    }

    private func same<First, Second, Third>(
        _ word: KeyPath<DashboardThreadStrings, (First, Second, Third) -> String>,
        _ values: (First, Second, Third),
        _ name: String
    ) {
        let app = Self.app[keyPath: word](values.0, values.1, values.2)
        #expect(app == Self.kit[keyPath: word](values.0, values.1, values.2), "\(name) of \(values)")
    }

    @Test func theWordsAreTheKitsInEnglish1() {
        same(\.otherNetworks, "otherNetworks")
        same(\.myNetwork, "myNetwork")
        same(\.noPreferredNetwork, "noPreferredNetwork")
        same(\.moreInfo, "moreInfo")
        same(\.addOpenThreadBorderRouter, "addOpenThreadBorderRouter")
        same(\.resetBorderRouter, "resetBorderRouter")
        same(\.addToMyNetwork, "addToMyNetwork")
        same(\.defaultRouterNotFound, "defaultRouterNotFound")
        same(\.defaultRouter, "defaultRouter")
        same(\.setDefaultRouter, "setDefaultRouter")
        same(\.noRoutersOtbrNetwork, "noRoutersOtbrNetwork")
        same(\.addDatasetFromTlv, "addDatasetFromTlv")
        same(\.addDataset, "addDataset")
        same(\.addDatasetLabel, "addDatasetLabel")
        same(\.addDatasetButton, "addDatasetButton")
        same(\.confirmResetBorderRouter, "confirmResetBorderRouter")
        same(\.confirmResetBorderRouterText, "confirmResetBorderRouterText")
        same(\.confirmSetDatasetBorderRouter, "confirmSetDatasetBorderRouter")
        same(\.confirmSetDatasetBorderRouterText, "confirmSetDatasetBorderRouterText")
        same(\.otbrConfigFailed, "otbrConfigFailed")
        same(\.confirmDeleteDataset, "Alpha", "confirmDeleteDataset")
        same(\.confirmDeleteDatasetText, "confirmDeleteDatasetText")
        same(\.noBorderRouters, "noBorderRouters")
        same(\.noPreferredRouter, "noPreferredRouter")
        same(\.borderRouters, 0, "borderRouters")
        same(\.borderRouters, 1, "borderRouters")
        same(\.borderRouters, 2, "borderRouters")
        same(\.borderRouters, 7, "borderRouters")
        same(\.managedByHomeAssistant, "managedByHomeAssistant")
        same(\.operationalDataset, "operationalDataset")
        same(\.changeChannel, "changeChannel")
        same(\.changeChannelInitiatedTitle, "changeChannelInitiatedTitle")
        same(\.changeChannelInitiatedText, 0, "changeChannelInitiatedText")
        same(\.changeChannelInitiatedText, 1, "changeChannelInitiatedText")
        same(\.changeChannelInitiatedText, 2, "changeChannelInitiatedText")
        same(\.changeChannelInitiatedText, 7, "changeChannelInitiatedText")
        same(\.changeChannelInvalid, "changeChannelInvalid")
        same(\.changeChannelLabel, "changeChannelLabel")
        same(\.changeChannelMultiprotocolEnabledTitle, "changeChannelMultiprotocolEnabledTitle")
        same(\.changeChannelMultiprotocolEnabledText, "changeChannelMultiprotocolEnabledText")
        same(\.changeChannelRange, "changeChannelRange")
        same(\.changeChannelText, "changeChannelText")
        same(\.networkInfoTitle, "networkInfoTitle")
        same(\.networkInfoDescription, "networkInfoDescription")
        same(\.networkInfoNavLabel, "Alpha", "networkInfoNavLabel")
    }

    @Test func theWordsAreTheKitsInEnglish2() {
        same(\.networkInfoNetworkName, "networkInfoNetworkName")
        same(\.networkInfoChannel, "networkInfoChannel")
        same(\.networkInfoPanId, "networkInfoPanId")
        same(\.networkInfoExtendedPanId, "networkInfoExtendedPanId")
        same(\.networkInfoDatasetId, "networkInfoDatasetId")
        same(\.networkInfoOtbrUrl, "networkInfoOtbrUrl")
        same(\.networkInfoActiveDatasetTlvs, "networkInfoActiveDatasetTlvs")
        same(\.networkInfoLoadingOtbr, "networkInfoLoadingOtbr")
        same(\.networkInfoNotFound, "networkInfoNotFound")
        same(\.threadNetworkDeleteCredentials, "threadNetworkDeleteCredentials")
        same(\.threadNetworkSendCredentialsHa, "threadNetworkSendCredentialsHa")
        same(\.threadNetworkSendCredentialsHaDescription, "threadNetworkSendCredentialsHaDescription")
        same(\.threadNetworkSendCredentialsPhone, "threadNetworkSendCredentialsPhone")
        same(\.threadNetworkSendCredentialsPhoneDescription, "threadNetworkSendCredentialsPhoneDescription")
        same(\.threadNetworkMakePreferred, "threadNetworkMakePreferred")
    }
}
