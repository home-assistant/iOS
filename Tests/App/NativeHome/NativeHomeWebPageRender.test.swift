import Foundation
import HADashboardUIKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit
import WebKit

/// Lays out the pages that stay web pages: the frame with its web view, what it says while it
/// loads and when it cannot, and the sidebar page that hosts it under the native home's bar.
///
/// `.sharedState`: the frame loads from its own task, which sees the shared `Current` the stub
/// server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeHomeWebPageRenderTests {
    @Test func aSidebarSiteAndAnAddOnAreWebPages() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()

        #expect(viewModel.webPanels["grafana"] == .webpage(url: "https://grafana.example"))
        #expect(viewModel.location(forAddress: "/grafana") == .web(.webpage(url: "https://grafana.example")))
        #expect(viewModel.location(forAddress: "/app/zigbee2mqtt") == .web(.addon(slug: "zigbee2mqtt")))
    }

    @Test func anAddressThatIsNoPageSaysSoWithNothingToTryAgain() async {
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeWebFrame(server: ServerFixture.standard, source: .address("javascript:alert(1)")) { _ in },
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(L10n.NativeHome.Web.Error.title))
        #expect(labels.contains(L10n.NativeHome.Web.Error.address))
        #expect(!labels.contains(FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain))
    }

    @Test func anAddOnThatCouldNotBeOpenedIsTriedAgain() async {
        let stub = NativeHomeStubServer.install { _ in nil }
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeWebFrame(server: stub.server, source: .addon(slug: "grafana")) { _ in },
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        let failed = await driver.waitUntil { stub.sent("supervisor/ingress/info").count == 1 }
        #expect(failed)
        let asked = stub.sent("supervisor/ingress/info").count

        await #expect(driver.tapButton(titled: FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain))

        let askedAgain = await driver.waitUntil { stub.sent("supervisor/ingress/info").count > asked }
        #expect(askedAgain)
    }

    @Test func aPageLoadsInTheFramesWebView() async {
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeWebFrame(server: ServerFixture.standard, source: .address("https://grafana.invalid")) { _ in },
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }

        let loading = await driver.waitUntil {
            driver.views(of: WKWebView.self).first?.url?.host == "grafana.invalid"
        }
        #expect(loading)
    }

    @Test func aSidebarSiteIsShownUnderTheBarAndAnotherOneStartsClean() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let controller = UIHostingController(rootView: page(viewModel, .webpage(url: "https://grafana.invalid")))
        let driver = SwiftUIScreenDriver(controller: controller, size: CGSize(width: 390, height: 844))
        defer { driver.close() }
        await driver.settle()
        // A settings page a search opened over the site is pushed on the page's stack.
        viewModel.router.path = [NativeSettingsPage.registries(.areas).route]
        let pushed = await driver.waitUntil { driver.depth > 1 }
        #expect(pushed)

        controller.rootView = page(viewModel, .webpage(url: "https://other.invalid"))

        let popped = await driver.waitUntil { viewModel.router.path.isEmpty }
        #expect(popped)
        let loading = await driver.waitUntil {
            driver.views(of: WKWebView.self).contains { $0.url?.host == "other.invalid" }
        }
        #expect(loading)
    }

    @Test func aSidebarSitesAddressOpensItsPage() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let driver = await SwiftUIScreenDriver.show(
            NativeHomePage(viewModel: viewModel, address: "/grafana", title: "Grafana") {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("Bar item")
                }
            },
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let framed = await driver.waitUntil { !driver.views(of: WKWebView.self).isEmpty }
        #expect(framed)
    }

    @Test func aDashboardsCardsFrameTheirPagesThroughTheNativeHome() async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let driver = await SwiftUIScreenDriver.show(
            WebFrameProbe().modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }

        let framed = await driver.waitUntil { !driver.views(of: WKWebView.self).isEmpty }
        #expect(framed)
    }

    private func page(
        _ viewModel: NativeHomeViewModel,
        _ panel: DashboardWebPanel
    ) -> some View {
        NativeHomeWebPage(viewModel: viewModel, panel: panel, title: "Site") {
            ToolbarItem(placement: .topBarTrailing) {
                Text("Bar item")
            }
        }
    }

    /// A card that frames a page, as an iframe card does.
    private struct WebFrameProbe: View {
        @Environment(\.dashboardWebFrame) private var webFrame

        var body: some View {
            if let webFrame {
                webFrame("https://grafana.invalid")
            } else {
                Text("No frame")
            }
        }
    }
}
