import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The voice assistants' pages as the app draws them: each is the kit's page of its route, in the
/// native home's stack and from a row of another page that leads to it, with the app's words.
///
/// `.sharedState`: the pages read the server from their own tasks, which see the shared `Current`
/// the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeSettingsPageViewVoiceTests {
    @Test func aVoicePageIsDrawnByTheKitFromItsRoute() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()

        let body = NativeSettingsPageView(viewModel: viewModel, page: .voice(.assistants)).body

        #expect(String(describing: type(of: body)).contains("VoiceRouteView"))
    }

    @Test func aVoicePageIsLaidOutInTheStack() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let routes: [VoiceRoute] = [
            .assistants, .expose(assistants: ["conversation"]), .debugRun(pipelineId: nil),
            .debug(pipelineId: "01hz"), .assistDevices, .cloud(.start), .cloud(.login), .cloud(.register),
            .cloud(.forgotPassword), .cloud(.account),
        ]
        for route in routes {
            let driver = await SwiftUIScreenDriver.show(
                NativeSettingsPageView(viewModel: viewModel, page: .voice(route))
                    .nativeHomeEnvironment(viewModel),
                size: CGSize(width: 390, height: 844)
            )
            #expect(driver.depth == 1)
            #expect(!driver.views(of: UIView.self).isEmpty)
            driver.close()
        }
    }

    @Test func aPushedVoicePageIsDrawnFromItsRouteOfTheStack() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let route = NativeSettingsPage.voice(.expose(assistants: ["cloud.alexa"])).route
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeDestinationView(viewModel: viewModel, route: route, isHomeRoot: false) {
                ToolbarItem(placement: .topBarTrailing) { EmptyView() }
            },
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }

        #expect(driver.depth == 1)
        #expect(NativeSettingsPage(route: route) == .voice(.expose(assistants: ["cloud.alexa"])))
    }

    /// A row of a page (the assistants' "Expose" and "Assist devices", a pipeline's "Debug", an
    /// exposed entity, an Assist device, Cloud's sign-in) leads to the page at its address, read in full.
    @Test func aRowLeadsToAVoicePageByItsAddress() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var destinations: [String: Bool] = [:]
        let driver = await SwiftUIScreenDriver.show(
            DestinationProbe(paths: Self.probedPaths) { destinations[$0] = $1 }
                .modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { destinations.count == Self.probedPaths.count }

        #expect(destinations == [
            "/config/voice-assistants/assistants": true,
            "/config/voice-assistants/expose?assistants=conversation": true,
            "/config/voice-assistants/debug/01hz": true,
            "/config/voice-assistants/debug?pipeline=01hz": true,
            "/config/voice-assistants/assist/devices": true,
            "/config/entities/entity/light.ceiling": true,
            "/config/devices/device/abc123": true,
            "/config/cloud/login": true,
            "/config/cloud/register": true,
        ])
    }

    /// The settings are an administrator's: a row leads nowhere for anybody else.
    @Test func aRowLeadsNowhereForSomeoneWhoIsNotAnAdministrator() async {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(isAdmin: false)
        ).loadedViewModel()
        var destinations: [String: Bool] = [:]
        let paths = ["/config/voice-assistants", "/config/voice-assistants/expose"]
        let driver = await SwiftUIScreenDriver.show(
            DestinationProbe(paths: paths) { destinations[$0] = $1 }
                .modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { destinations.count == paths.count }

        #expect(destinations == ["/config/voice-assistants": false, "/config/voice-assistants/expose": false])
    }

    /// The pages say their words in the app's language where the app draws them.
    @Test func thePagesWordsAreTheApps() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        var title: String?
        let driver = await SwiftUIScreenDriver.show(
            WordsProbe { title = $0 }.modifier(NativeHomeSurroundings(viewModel: viewModel)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        _ = await driver.waitUntil { title != nil }

        #expect(title == FrontendStrings.uiPanelConfigDashboardVoiceAssistantsMain)
    }

    private static let probedPaths = [
        "/config/voice-assistants/assistants", "/config/voice-assistants/expose?assistants=conversation",
        "/config/voice-assistants/debug/01hz", "/config/voice-assistants/debug?pipeline=01hz",
        "/config/voice-assistants/assist/devices", "/config/entities/entity/light.ceiling",
        "/config/devices/device/abc123", "/config/cloud/login", "/config/cloud/register",
    ]

    /// Asks where a settings row would lead for each path, as a page's row does.
    private struct DestinationProbe: View {
        @Environment(\.dashboardConfigDestination) private var destination
        let paths: [String]
        let found: (String, Bool) -> Void

        var body: some View {
            VStack {
                ForEach(paths, id: \.self) { path in
                    let page = destination(path)
                    Text(path)
                        .onAppear { found(path, page != nil) }
                }
            }
        }
    }

    /// Reads the voice pages' words from where a page would.
    private struct WordsProbe: View {
        @Environment(\.dashboardVoiceStrings) private var strings
        let found: (String) -> Void

        var body: some View {
            Text(strings.title)
                .onAppear { found(strings.title) }
        }
    }
}
