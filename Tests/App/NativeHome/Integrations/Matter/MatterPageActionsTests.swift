#if os(iOS)
import HADashboardPanelsKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing

/// The Matter dialogs, from what they offer to how they end.
@Suite(.sharedState)
@MainActor
struct MatterPageActionsTests {
    private static let device = "matter-1"

    private func open(@ViewBuilder _ sheet: (DashboardPanelsPreviewHost) -> some View) -> IntegrationPageDriver {
        IntegrationPageDriver { host in NavigationStack { sheet(host) } }
    }

    @Test(arguments: [true, false])
    func aDeviceIsSharedForAWhile(isRefused: Bool) async {
        let page = open { MatterOpenCommissioningWindowSheet(host: $0, deviceId: Self.device) }
        defer { page.screen.close() }
        page.host.integrationsServer.refusal = isRefused ? DashboardPanelError(message: "No") : nil
        await #expect(page.tap(FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowStartCommissioning))
        await #expect(page.says(
            isRefused
                ? FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowFailed
                : FrontendStrings.uiPanelConfigMatterOpenCommissioningWindowSuccess
        ))
    }

    @Test func aPingThatGetsNoAnswerIsSaid() async {
        let page = open { MatterPingNodeSheet(host: $0, deviceId: Self.device) }
        defer { page.screen.close() }
        page.host.integrationsServer.refusal = DashboardPanelError(message: "No")
        await #expect(page.tap(FrontendStrings.uiPanelConfigMatterPingNodeStartPing))
        await #expect(page.says(FrontendStrings.uiPanelConfigMatterPingNodePingFailed))
    }

    @Test func aFabricIsOnlyRemovedOnceThatIsConfirmed() async {
        let page = open { MatterManageFabricsSheet(host: $0, deviceId: Self.device) }
        defer { page.screen.close() }
        await #expect(page.tap("Apple Home"))
        await #expect(page.screen.waitUntil { page.screen.alert != nil })
        page.host.integrationsServer.refusal = DashboardPanelError(message: "No")
        await page.answer(with: FrontendStrings.uiCommonRemove)
        await #expect(page.screen.waitUntil(timeout: 20) {
            page.screen.alert?.message == FrontendStrings.uiPanelConfigMatterManageFabricsRemoveFabricFailedText
        })
    }

    // MARK: A lock's users

    @Test func aUserIsOnlyDeletedOnceThatIsConfirmed() async {
        let page = open { MatterLockManageSheet(host: $0, entityId: "lock.front_door") }
        defer { page.screen.close() }
        let count = page.host.integrationsServer.matter.lockUsers.count
        await #expect(page.tap(FrontendStrings.uiCommonDelete))
        await #expect(page.asks(FrontendStrings.uiPanelConfigMatterLockUsersDelete))
        #expect(page.host.integrationsServer.matter.lockUsers.count == count)
        await page.answer(with: FrontendStrings.uiCommonDelete)
        await #expect(page.screen.waitUntil { page.host.integrationsServer.matter.lockUsers.count == count - 1 })
    }

    @Test func aUserWithATooShortCodeIsNotAdded() async {
        let page = open { MatterLockManageSheet(host: $0, entityId: "lock.front_door") }
        defer { page.screen.close() }
        let count = page.host.integrationsServer.matter.lockUsers.count
        await #expect(page.tap(FrontendStrings.uiPanelConfigMatterLockUsersAdd))
        await #expect(page.says(FrontendStrings.uiPanelConfigMatterLockCredentialsData))
        await page.screen.type("12")
        await #expect(page.screen.tapBarButton(titled: FrontendStrings.uiPanelConfigMatterLockUsersAdd))
        await #expect(page.says("PIN code must be"))
        #expect(page.host.integrationsServer.matter.lockUsers.count == count)
    }

    // MARK: The options

    @Test func aDeviceIsCommissionedByItsCode() async {
        let page = open { MatterOptionsPage(host: $0) }
        defer { page.screen.close() }
        await #expect(page.tap(FrontendStrings.uiPanelConfigMatterPanelCommissionDeviceAction))
        await #expect(page.asks(FrontendStrings.uiPanelConfigMatterPanelPromptsCommissionDeviceTitle))
        await page.answer("MT:1", with: FrontendStrings.uiPanelConfigMatterPanelPromptsCommissionDeviceConfirm)
        await #expect(page.screen.waitUntil {
            page.requests.contains {
                if case .matter(.commission(code: "MT:1", _)) = $0 { true } else { false }
            }
        })
    }

    @Test(arguments: [
        (
            FrontendStrings.uiPanelConfigMatterPanelSetWifiCredentialsAction,
            FrontendStrings.uiPanelConfigMatterPanelPromptsNetworkNameTitle,
            FrontendStrings.uiPanelConfigMatterPanelPromptsNetworkNameConfirm
        ),
        (
            FrontendStrings.uiPanelConfigMatterPanelSetThreadCredentialsAction,
            FrontendStrings.uiPanelConfigMatterPanelPromptsSetThreadTitle,
            FrontendStrings.uiPanelConfigMatterPanelPromptsSetThreadConfirm
        ),
        (
            FrontendStrings.uiPanelConfigMatterPanelAddSharedDeviceAction,
            FrontendStrings.uiPanelConfigMatterPanelPromptsAddSharedDeviceTitle,
            FrontendStrings.uiPanelConfigMatterPanelPromptsAddSharedDeviceConfirm
        ),
    ])
    func eachOptionAsksForWhatItNeeds(action: String, title: String, confirm: String) async {
        let page = open { MatterOptionsPage(host: $0) }
        defer { page.screen.close() }
        await #expect(page.says(action))
        // Two of the options can have the same word on their button.
        for occurrence in 0 ..< 3 where page.screen.alert?.title != title {
            if page.screen.alert != nil {
                await page.screen.tapAlertButton(L10n.cancelLabel)
            }
            await page.screen.tapButton(titled: action, occurrence: occurrence)
            await page.screen.waitUntil(timeout: 2) { page.screen.alert?.title == title }
        }
        #expect(page.screen.alert?.title == title)
        #expect(page.screen.alert?.actions.contains { $0.title == confirm } == true)
    }

    // MARK: Refusals

    @Test func aPageThatCouldNotReadWhatItShowsSaysSo() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.refusal = DashboardPanelError(message: "Not allowed")
        for (view, text) in [
            (
                AnyView(MatterVisualizationPage(host: host)),
                FrontendStrings.format(
                    FrontendStrings.uiPanelConfigMatterVisualizationErrorLoading,
                    ["error": "Not allowed"]
                )
            ),
            (
                AnyView(MatterLockManageSheet(host: host, entityId: "lock.front_door")),
                FrontendStrings.uiPanelConfigMatterLockErrorsLoadFailed
            ),
        ] {
            let page = IntegrationPageDriver(host: host) { _ in NavigationStack { view } }
            await #expect(page.says(text))
            page.screen.close()
        }
    }

    @Test func aServerWithoutMatterSaysThatNothingCouldBeRead() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.configEntries = []
        let page = IntegrationPageDriver(host: host) { host in NavigationStack { MatterDashboardPage(host: host) } }
        defer { page.screen.close() }
        await #expect(page.says(L10n.NativeHome.Integrations.Common.failedToLoad))
    }
}
#endif
