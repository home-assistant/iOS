import Shared
import SwiftUI

/// A view of a dashboard in a sheet, growing out of what was tapped. It is a stack of its own:
/// a tap inside that navigates pushes over it, and what a tap presents is presented over the sheet.
struct NativeHomeSheetView: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    let sheet: NativeHomeSheet
    /// The namespace the tapped card is a transition source in.
    let sourceNamespace: Namespace.ID
    /// What the cards inside the sheet are transition sources in, for what they open in turn.
    @Namespace private var transitionNamespace

    var body: some View {
        NavigationStack(path: viewModel.router.binding(\.sheetPath)) {
            NativeHomeDestinationView(
                viewModel: viewModel,
                route: sheet.route,
                isHomeRoot: false,
                showsMenu: false,
                isSheetRoot: true
            ) {
                barItems(for: sheet.route)
            }
            .navigationDestination(for: String.self) { route in
                NativeHomeDestinationView(viewModel: viewModel, route: route, isHomeRoot: false, showsMenu: false) {
                    barItems(for: route)
                }
            }
        }
        .nativeHomeThemeRebuild(viewModel)
        .nativeHomeEnvironment(viewModel)
        .environment(\.dashboardTransitionNamespace, transitionNamespace)
        .environment(\.dashboardStatusMessage, viewModel.statusMessage)
        .modifier(NativeHomePresentations(
            viewModel: viewModel,
            transitionNamespace: transitionNamespace,
            // The sheet is there only while it is up, and nothing of the pages goes over it.
            isOnTop: true
        ))
        .modify { view in
            if #available(iOS 18.0, *), let sourceID = sheet.sourceID {
                view.navigationTransition(.zoom(sourceID: sourceID, in: sourceNamespace))
            } else {
                view
            }
        }
    }

    /// The way out of the sheet, and before it the editor of the area a screen of it shows. Beside
    /// a large title both are at the trailing end, where the way out stays the last.
    @ToolbarContentBuilder
    private func barItems(for route: String) -> some ToolbarContent {
        if NativeHomePath.areaId(forViewPath: route) != nil, let title = viewModel.editTitle(forViewPath: route) {
            ToolbarItem(placement: .topBarTrailing) {
                NativeHomeBarActionButton(action: .edit, title: title) {
                    viewModel.edit(viewPath: route)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                closeButton
            }
        } else {
            ToolbarItem(placement: .cancellationAction) {
                closeButton
            }
        }
    }

    private var closeButton: some View {
        CloseButton(alternativeAction: { viewModel.router.areaSheet = nil })
            .tint(.primary)
    }
}

#Preview {
    NativeHomeSheetView(
        viewModel: NativeHomeViewModel(server: ServerFixture.standard),
        sheet: NativeHomeSheet(route: "areas-living_room", sourceID: nil),
        sourceNamespace: Namespace().wrappedValue
    )
}
