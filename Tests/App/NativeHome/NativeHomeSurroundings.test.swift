import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// What the pages of the native home are given to open an automation's editor with.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeSurroundingsTests {
    /// Keeps what a page is given.
    private final class Given {
        var editor: DashboardAutomationEditorAction?
    }

    private struct Page: View {
        @Environment(\.dashboardAutomationEditor) private var editor
        let given: Given

        var body: some View {
            given.editor = editor
            return Text(verbatim: "Page")
        }
    }

    @Test func anAdministratorsPagesOpenAnEditorOverTheWholeScreen() async throws {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(isAdmin: true)
        ).loadedViewModel()
        let given = Given()
        let driver = await SwiftUIScreenDriver.show(Page(given: given).nativeHomeEnvironment(viewModel))
        defer { driver.close() }

        let open = try #require(given.editor)
        open(.scriptEditor(id: nil), initialConfig: .object(["alias": "Copied script"]))
        #expect(viewModel.router.editor?.route == "automations:/config/script/edit/new")
        #expect(viewModel.router.editor?.initialConfig == .object(["alias": "Copied script"]))

        // Inside the editor another one is pushed: it would take the place of the first.
        let inside = Given()
        let editor = await SwiftUIScreenDriver.show(Page(given: inside).nativeHomeEnvironment(viewModel))
        defer { editor.close() }
        #expect(inside.editor == nil)
        viewModel.stop()
    }

    @Test func nobodyElsesPagesOpenAnEditor() async {
        let viewModel = await NativeHomeStubServer.install(
            reply: NativeHomeStubServer.homeReply(isAdmin: false)
        ).loadedViewModel()
        let given = Given()
        let driver = await SwiftUIScreenDriver.show(Page(given: given).nativeHomeEnvironment(viewModel))
        defer { driver.close() }

        #expect(given.editor == nil)
        viewModel.stop()
    }
}
