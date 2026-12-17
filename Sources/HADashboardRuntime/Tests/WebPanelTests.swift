import Foundation
@testable import HADashboardRuntime
import Testing

/// The pages that are a web page and stay one, and how a framed page is proportioned.
struct WebPanelTests {
    @Test func theKindsOfWebPanelAreTheServers() {
        #expect(DashboardWebPanel.Component.allCases.map(\.rawValue) == ["iframe", "app", "custom"])
    }

    @Test func aWebpagePanelIsReadWithItsAddress() {
        let panel = DashboardWebPanel(panel: ["component_name": "iframe", "config": ["url": "https://grafana.example"]])
        #expect(panel == .webpage(url: "https://grafana.example"))
        #expect(DashboardWebPanel(panel: ["component_name": "iframe", "config": [:]]) == nil)
        #expect(DashboardWebPanel(panel: ["component_name": "iframe", "config": ["url": ""]]) == nil)
    }

    @Test func anAddOnsPanelIsReadWithItsSlug() {
        #expect(
            DashboardWebPanel(panel: ["component_name": "app", "config": ["addon": "core_ssh"]])
                == .addon(slug: "core_ssh")
        )
        // As servers registered them before add-ons had a panel of their own.
        #expect(
            DashboardWebPanel(panel: ["component_name": "custom", "config": ["ingress": "core_ssh"]])
                == .addon(slug: "core_ssh")
        )
        // Any other custom panel is the frontend's to run, and not a page to frame.
        #expect(DashboardWebPanel(panel: ["component_name": "custom", "config": ["_panel_custom": [:]]]) == nil)
        #expect(DashboardWebPanel(panel: ["component_name": "lovelace", "config": ["mode": "storage"]]) == nil)
    }

    @Test func anAddressCanNameAnAddOnOutright() {
        #expect(DashboardWebPanel(address: "/app/core_ssh") == .addon(slug: "core_ssh"))
        #expect(DashboardWebPanel(address: "/hassio/ingress/a0d7b954_vscode") == .addon(slug: "a0d7b954_vscode"))
        #expect(DashboardWebPanel(address: "/app") == nil)
        #expect(DashboardWebPanel(address: "/hassio/dashboard") == nil)
        #expect(DashboardWebPanel(address: "/lovelace/app") == nil)
    }

    @Test func theServersPanelsAreKeptByTheirAddress() {
        var data = DashboardServerData()
        data.applyRegistries([DashboardServerData.Key.panels: [
            "lovelace": ["component_name": "lovelace", "config": ["mode": "storage"]],
            "grafana": ["component_name": "iframe", "config": ["url": "https://grafana.example"]],
            "core_ssh": ["component_name": "app", "config": ["addon": "core_ssh"]],
        ]])
        #expect(data.webPanels == [
            "grafana": .webpage(url: "https://grafana.example"),
            "core_ssh": .addon(slug: "core_ssh"),
        ])
    }

    // MARK: - A "Webpage" dashboard

    @Test func aWebpageDashboardIsOnePanelViewThatFramesThePage() throws {
        let saved = try HADashboardParser.dashboard(from: [
            "strategy": ["type": "iframe", "url": "https://grafana.example", "title": "Grafana"],
        ])
        #expect(HADashboardStrategyResolver.supportedDashboardStrategies.contains("iframe"))
        let dashboard = HADashboardStrategyResolver(hass: HomeAssistantSnapshot()).resolved(saved)
        #expect(dashboard.strategy == nil)
        let view = try #require(dashboard.views.first)
        #expect(dashboard.views.count == 1)
        #expect(view.strategy == nil)
        #expect(view.type == .panel)
        #expect(view.title == "Grafana")
        guard case let .iframe(card)? = view.cards.first?.content else {
            Issue.record("the view's card is not a framed page")
            return
        }
        #expect(card.url == "https://grafana.example")
    }

    @Test func aDashboardFromAStrategyWithNoPortStaysOne() throws {
        let saved = try HADashboardParser.dashboard(from: ["strategy": ["type": "custom:mushroom"]])
        #expect(HADashboardStrategyResolver(hass: HomeAssistantSnapshot()).resolved(saved).strategy != nil)
    }

    // MARK: - A frame's proportions

    @Test(arguments: [
        ("16:9", 0.5625), ("16x9", 0.5625), ("2", 0.5), ("1.6:1", 0.625), ("50%", 0.5), (" 75 % ", 0.75),
        (".5", 2.0),
    ])
    func anAspectRatioIsReadAsTheFrontendReadsIt(text: String, expected: Double) throws {
        let ratio = try #require(WebFrameAspectRatio.heightOverWidth(text))
        #expect(abs(ratio - expected) < 0.0001)
    }

    @Test(arguments: ["", "wide", "16:9:4", "0:9", "16:0", "0%", "-50%", "1e3", "."])
    func anythingElseIsNoAspectRatio(text: String) {
        #expect(WebFrameAspectRatio.heightOverWidth(text) == nil)
    }

    @Test func aFrameWithNoRatioIsHalfAsTallAsWide() {
        #expect(WebFrameAspectRatio.heightOverWidth(nil) == nil)
        #expect(WebFrameAspectRatio.defaultHeightOverWidth == 0.5)
    }
}
