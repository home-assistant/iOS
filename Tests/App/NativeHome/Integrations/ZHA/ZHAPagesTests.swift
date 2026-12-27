#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import Testing

/// What the Zigbee pages' fixture server answers, and that it keeps what the pages change.
@MainActor
struct ZHAPagesTests {
    @Test func theFixturesReadAsTheFrontendsTypes() throws {
        let server = DashboardZHAPreviewServer()
        let devices = try ZHADevice.list(from: server.answer(.devices).get())
        #expect(devices.count == 6)
        #expect(devices.first?.isActiveCoordinator == true)
        #expect(devices.filter { !$0.isAvailable }.map(\.name) == ["Philips RWL021"])
        let groups = try ZHAGroup.list(from: server.answer(.groups).get())
        #expect(groups.map(\.name) == ["All plugs", "Office lights"])
        let settings = try ZHANetworkSettings(value: server.answer(.networkSettings).get())
        #expect(settings.channel == 15)
        #expect(settings.radioType == "ezsp")
        let configuration = try ZHAConfiguration(value: server.answer(.configuration).get())
        #expect(configuration.otherSections == ["zha_alarm_options"])
        #expect(configuration.number(.defaultLightTransition) == 0.5)
    }

    @Test func theServerKeepsWhatThePagesChange() throws {
        let server = DashboardZHAPreviewServer()
        let member = ZHAGroupMember(ieee: DashboardZHAPreviewFixtures.plugIEEE, endpointId: 1)
        let created = try ZHAGroup(value: server.answer(.addGroup(name: "New", id: nil, members: [member])).get())
        #expect(created?.groupId == 6)
        #expect(created?.members.map(\.member) == [member])
        let emptied = try ZHAGroup(value: server.answer(.removeGroupMembers(groupId: 6, members: [member])).get())
        #expect(emptied?.members.isEmpty == true)
        _ = server.answer(.removeGroups(ids: [6]))
        #expect(server.groups.count == 2)
        _ = server.answer(.changeChannel(25))
        #expect(server.channel == 25)
        _ = server.answer(.removeDevice(ieee: DashboardZHAPreviewFixtures.buttonIEEE))
        #expect(server.devices.count == 5)
        _ = server.answer(.updateConfiguration(["zha_options": ["enable_identify_on_join": false]]))
        let configuration = try ZHAConfiguration(value: server.answer(.configuration).get())
        #expect(!configuration.bool(.enableIdentifyOnJoin))
    }

    @Test func theHostRecordsWhatWasAsked() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        _ = await host.integrations(.zha(.networkSettings))
        #expect(host.integrationsServer.requests == [.zha(.networkSettings)])
        host.integrationsServer.refusal = DashboardPanelError(message: "No")
        let refused = await host.integrations(.zha(.devices))
        #expect(refused == .failure(DashboardPanelError(message: "No")))
    }

    @Test func thePairingMessagesAreADeviceBeingSetUp() {
        let events = DashboardZHAPreviewFixtures.permitMessages.map(ZHAPermitEvent.init(value:))
        let statuses: [ZHAPairingStatus?] = events.compactMap {
            if case let .device(device) = $0 {
                return device.pairingStatus
            }
            return nil
        }
        #expect(statuses == [.paired, .interviewComplete])
    }
}
#endif
