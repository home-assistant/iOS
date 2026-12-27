import Shared
import SwiftUI

/// The editor of an automation, a script or a scene over the whole screen, for all the room there
/// is. It is a stack of its own: a page opened from it (its traces, its category) is pushed over it,
/// and what it asks for (an entity's details) is presented over it.
struct NativeHomeEditorView: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    let editor: NativeHomeSheet
    @Namespace private var transitionNamespace

    var body: some View {
        NavigationStack(path: viewModel.router.binding(\.editorPath)) {
            // The editor draws its own way out, which asks before what was changed is lost.
            NativeHomeDestinationView(
                viewModel: viewModel,
                route: editor.route,
                isHomeRoot: false,
                showsMenu: false,
                isSheetRoot: true,
                initialConfig: editor.initialConfig
            ) {
                barItems(for: editor.route)
            }
            .navigationDestination(for: String.self) { route in
                NativeHomeDestinationView(viewModel: viewModel, route: route, isHomeRoot: false, showsMenu: false) {
                    barItems(for: route)
                }
            }
        }
        .environment(\.dashboardBarHasLeadingItems, true)
        .nativeHomeThemeRebuild(viewModel)
        .nativeHomeEnvironment(viewModel)
        .environment(\.dashboardTransitionNamespace, transitionNamespace)
        .environment(\.dashboardStatusMessage, viewModel.statusMessage)
        .modifier(NativeHomePresentations(
            viewModel: viewModel,
            transitionNamespace: transitionNamespace,
            isOnTop: true,
            isInEditor: true
        ))
    }

    /// The editor of the area a pushed screen shows. A pushed screen has the way back, so there is
    /// no close button beside it.
    @ToolbarContentBuilder
    private func barItems(for route: String) -> some ToolbarContent {
        if NativeHomePath.areaId(forViewPath: route) != nil, let title = viewModel.editTitle(forViewPath: route) {
            ToolbarItem(placement: .topBarTrailing) {
                NativeHomeBarActionButton(action: .edit, title: title) {
                    viewModel.edit(viewPath: route)
                }
            }
        }
    }
}

#Preview {
    NativeHomeEditorView(
        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
        editor: NativeHomeSheet(route: "automations:/config/automation/edit/new", sourceID: nil)
    )
}
