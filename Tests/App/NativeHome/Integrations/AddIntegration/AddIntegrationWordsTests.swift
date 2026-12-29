import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// What "Add integration" says is the frontend's, filled in with what it is about.
@MainActor
struct AddIntegrationWordsTests {
    private let raven = IntegrationDescription(domain: "raven", name: "Raven", supportedBy: "hue")
    private let hue = IntegrationDescription(domain: "hue", name: "Philips Hue", hasConfigFlow: true)

    @Test func aQuestionNamesWhatItIsAbout() {
        #expect(AddIntegrationQuestion.new(hue).title == "Do you want to set up Philips Hue?")
        #expect(AddIntegrationQuestion.new(hue).text == nil)
        #expect(AddIntegrationQuestion.supportedBy(raven, supporter: hue).title == "Raven")
        #expect(
            AddIntegrationQuestion.supportedBy(raven, supporter: hue).text
                == "Support for Raven devices is provided by Philips Hue. Do you want to continue?"
        )
        #expect(
            AddIntegrationQuestion.alreadySetUp(hue).text
                == "Philips Hue supports only one configuration. Adding additional ones is not needed."
        )
        #expect(AddIntegrationQuestion.yaml(hue).text?.contains("'configuration.yaml'") == true)
        #expect(AddIntegrationQuestion.noSetUp.confirm == nil)
    }

    @Test func aMissingProtocolNamesTheBrandOfTheDevice() {
        let zigbee = AddIntegrationQuestion.protocolMissing(.zha, brand: "IKEA")
        #expect(zigbee.title == "Zigbee is not set up")
        #expect(
            zigbee.text?
                .hasPrefix("To add a IKEA device, you first need supported hardware and the Zigbee") == true
        )
        let matter = AddIntegrationQuestion.protocolMissing(.matter, brand: nil)
        #expect(matter.text?.hasPrefix("To add a Matter device, you first need the Matter integration") == true)
        #expect(matter.confirm == FrontendStrings.uiPanelConfigIntegrationsConfigFlowProceed)
    }

    @Test func everyQuestionAndGroupHasWords() {
        let questions: [AddIntegrationQuestion] = [
            .new(hue), .supportedBy(raven, supporter: hue), .alreadySetUp(hue), .yaml(hue), .noSetUp,
            .protocolMissing(.zwaveJS, brand: nil),
        ]
        for question in questions {
            #expect(!question.title.isEmpty)
            #expect(question.text?.contains("{") != true, "\(question)")
        }
        #expect(AddIntegrationSearchSection.allCases.map(\.title) == ["Brands", "Integrations", "Helpers"])
        #expect((IntegrationProtocol.offered + [.unknown]).map(\.addDeviceTitle) == [
            "Add Zigbee device", "Add Z-Wave device", "Add Matter device", "Add device",
        ])
    }

    @Test(arguments: [(5, 0), (6, 0), (7, 2), (20, 15)])
    func aSearchShowsFiveOfAGroupAndCountsTheRest(found: Int, hidden: Int) {
        #expect(AddIntegrationSearchSection.hiddenCount(of: found, isExpanded: false) == hidden)
        #expect(AddIntegrationSearchSection.hiddenCount(of: found, isExpanded: true) == 0)
    }

    @Test func aBrandsPageAsksWhatTheFrontendAsks() {
        let ikea = IntegrationDescription(domain: "ikea", name: "IKEA", iotStandards: ["zigbee"])
        let apple = IntegrationDescription(domain: "apple", name: "Apple", integrations: [hue])
        func heading(_ integration: IntegrationDescription, _ hasDiscovered: Bool) -> String {
            AddIntegrationBrandPage<DashboardPanelsPreviewHost>.heading(of: integration, hasDiscovered: hasDiscovered)
        }
        #expect(heading(ikea, false) == "What type of device is it?")
        #expect(heading(ikea, true) == "What do you want to add?")
        #expect(heading(hue, true) == "Want to add these discovered devices?")
        #expect(heading(hue, false) == "What do you want to add?")
        #expect(heading(apple, true) == "What do you want to add?")
    }

    @Test func aRowSaysWhatTheFrontendsSays() {
        let custom = IntegrationDescription(
            domain: "hue", name: "Hue", hasConfigFlow: true, isCustom: true, replacesBuiltIn: true, isCloud: true
        )
        #expect(AddIntegrationRow(custom, leadsToPage: false, isDiscovered: true).details == [
            "Discovered", "Custom integration that replaces a Core component", "Requires Internet",
        ])
        let yaml = IntegrationDescription(domain: "evcnet", name: "50five", type: .hub, isCustom: true)
        #expect(AddIntegrationRow(yaml, leadsToPage: false).details == ["Custom integration", "YAML"])
        let apple = IntegrationDescription(domain: "apple", name: "Apple", integrations: [hue, raven])
        #expect(AddIntegrationRow(apple, leadsToPage: true, listsIntegrations: true).details == ["Philips Hue, Raven"])
        #expect(AddIntegrationRow(apple, leadsToPage: true).details.isEmpty)
        #expect(AddIntegrationRow(apple, leadsToPage: true).accessory == .page)
    }

    @Test func discoveredDevicesShareARowByIntegration() {
        func rows(_ domains: [String]) -> [DiscoveredDeviceRow] {
            domains.enumerated().map { index, domain in
                DiscoveredDeviceRow(
                    flow: DiscoveredFlow(flowId: "\(index)", handler: domain, source: .zeroconf),
                    title: "Device \(index)",
                    integration: domain
                )
            }
        }
        let grouped = AddIntegrationDiscoveredSection.groups(of: rows(["hue", "cast", "hue"]))
        #expect(grouped.map { $0.map(\.flow.flowId) } == [["0", "2"], ["1"]])
        // Those of one integration alone are listed one by one.
        #expect(AddIntegrationDiscoveredSection.groups(of: rows(["hue", "hue"])).count == 2)
    }
}
