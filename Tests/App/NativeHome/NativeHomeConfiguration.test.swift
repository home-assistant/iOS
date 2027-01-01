import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
import SharedTesting
import Testing

/// The choices the Native UI experiment leaves to whoever is trying it are kept on the device, and
/// one a later build saved reads as the default.
///
/// `.sharedState`: writes defaults suites of its own and removes them.
@Suite(.sharedState)
struct NativeHomeConfigurationTests {
    private func makeDefaults() throws -> (UserDefaults, String) {
        let name = "NativeHomeConfigurationTests.\(UUID().uuidString)"
        return try (#require(UserDefaults(suiteName: name)), name)
    }

    @Test func aFreshInstallSaysTheServerIsOutOfReachOverTheTabBar() throws {
        let (defaults, name) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }

        let configuration = NativeHomeConfiguration(defaults: defaults)

        #expect(configuration.disconnectedStyle == .bottomAccessory)
        #expect(configuration.viewPickerStyle == .titleMenu)
        #expect(configuration.automationEditorStyle == .platform)
        #expect(!configuration.usesPlatformComponents)
        #expect(configuration.swipesBetweenViews)
        #expect(configuration.componentStyle == .frontend)
    }

    @Test(arguments: [true, false])
    func whetherTheSystemsComponentsAreUsedIsKept(isOn: Bool) throws {
        let (defaults, name) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(!isOn, forKey: "nativeHome.usesPlatformComponents")

        NativeHomeConfiguration(defaults: defaults).usesPlatformComponents = isOn

        let kept = NativeHomeConfiguration(defaults: defaults)
        #expect(kept.usesPlatformComponents == isOn)
        #expect(kept.componentStyle == (isOn ? .platform : .frontend))
    }

    @Test(arguments: [true, false])
    func whetherASwipeGoesBetweenViewsIsKept(isOn: Bool) throws {
        let (defaults, name) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set(!isOn, forKey: "nativeHome.swipesBetweenViews")

        NativeHomeConfiguration(defaults: defaults).swipesBetweenViews = isOn

        #expect(NativeHomeConfiguration(defaults: defaults).swipesBetweenViews == isOn)
    }

    @Test(arguments: NativeHomeDisconnectedStyle.allCases)
    func whereTheServerIsSaidToBeOutOfReachIsKept(style: NativeHomeDisconnectedStyle) throws {
        let (defaults, name) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }

        NativeHomeConfiguration(defaults: defaults).disconnectedStyle = style

        #expect(NativeHomeConfiguration(defaults: defaults).disconnectedStyle == style)
    }

    @Test(arguments: NativeHomeAutomationEditorStyle.allCases)
    func howTheAutomationEditorLooksIsKept(style: NativeHomeAutomationEditorStyle) throws {
        let (defaults, name) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }

        NativeHomeConfiguration(defaults: defaults).automationEditorStyle = style

        #expect(NativeHomeConfiguration(defaults: defaults).automationEditorStyle == style)
    }

    @Test func aChoiceThisBuildDoesNotKnowReadsAsTheDefault() throws {
        let (defaults, name) = try makeDefaults()
        defer { defaults.removePersistentDomain(forName: name) }
        defaults.set("hologram", forKey: "nativeHome.disconnectedStyle")
        defaults.set("hologram", forKey: "nativeHome.automationEditorStyle")

        #expect(NativeHomeConfiguration(defaults: defaults).disconnectedStyle == .bottomAccessory)
        #expect(NativeHomeConfiguration(defaults: defaults).automationEditorStyle == .platform)
    }

    @Test func everyEditorStyleHasAStableNameATitleOfItsOwnAndALook() {
        let styles = NativeHomeAutomationEditorStyle.allCases
        #expect(styles.map(\.rawValue) == ["platform", "homeAssistant"])
        #expect(styles.map(\.id) == styles.map(\.rawValue))
        #expect(Set(styles.map(\.title)).count == styles.count)
        #expect(styles.map(\.dashboardStyle) == [.platform, .homeAssistant])
    }

    @Test func everyPlaceHasAStableNameAndATitleOfItsOwn() {
        #expect(
            NativeHomeDisconnectedStyle.allCases.map(\.rawValue)
                == ["bottomAccessory", "subtitle", "barButton", "banner"]
        )
        #expect(Set(NativeHomeDisconnectedStyle.allCases.map(\.title)).count == 4)
        #expect(NativeHomeDisconnectedStyle.allCases.map(\.id) == NativeHomeDisconnectedStyle.allCases.map(\.rawValue))
    }
}
