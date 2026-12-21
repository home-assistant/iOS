import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// The settings' pages the app draws are found by the addresses the frontend gives them, and the
/// router pushes them, from a tap or a link, for an administrator.
@MainActor
struct NativeConfigPageTests {
    @Test func everyPageIsFoundByItsAddressAndItsRoute() {
        for page in NativeConfigPage.allCases {
            #expect(NativeConfigPage(address: page.address) == page)
            #expect(NativeConfigPage(route: page.route) == page)
        }
        #expect(Set(NativeConfigPage.allCases.map(\.address)).count == NativeConfigPage.allCases.count)
    }

    @Test func aPageIsFoundByTheFrontendsOtherAddressesForIt() {
        #expect(NativeConfigPage(address: "/config/logs?filter=hue") == .logs)
        #expect(NativeConfigPage(address: "/config/system/") == .system)
        #expect(NativeConfigPage(address: "/config/backup/overview") == .backups)
        #expect(NativeConfigPage(address: "/config/voice-assistants/expose") == .voiceAssistants)
        #expect(NativeConfigPage(address: "/developer-tools/state") == .toolsStates)
        #expect(NativeConfigPage(address: "/developer-tools/service") == .toolsActions)
        #expect(NativeConfigPage(address: "/config/tools/template") == .toolsTemplate)
        #expect(NativeConfigPage(address: "/developer-tools/yaml") == .toolsYAML)
        #expect(NativeConfigPage(address: "/config/tools/assist") == .toolsAssist)
        #expect(NativeConfigPage(address: "/config/tools/action-history") == nil)
        #expect(NativeConfigPage(address: "/config/devices/device/abc") == nil)
    }

    @Test func theSystemsAndDevelopersPagesArePushedFromALink() async {
        let router = NativeHomeRouter(context: DashboardContext())
        let dataSource = NativeHomeRouterDataSourceStub()
        router.dataSource = dataSource
        router.didMove(to: "/home")

        router.open(address: "/developer-tools/template")
        for _ in 0 ..< 5 {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(5))
        }

        #expect(router.path == [NativeConfigPage.toolsTemplate.route])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func theSettingsFirstPageOpensTheAppsSettings() {
        let router = NativeHomeRouter(context: DashboardContext())
        // The router holds its data source weakly.
        let dataSource = NativeHomeRouterDataSourceStub()
        router.dataSource = dataSource
        var opened = 0
        router.onOpenSettings = { opened += 1 }

        router.openPage("/config/dashboard")

        #expect(opened == 1)
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }
}
