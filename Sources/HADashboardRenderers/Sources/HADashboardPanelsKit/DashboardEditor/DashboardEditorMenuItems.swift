import HADashboardRuntimeKit
import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The items of the menu that edits a card, a badge or a section.
struct DashboardEditorMenuItems: View {
    @EnvironmentObject private var model: DashboardEditorModel

    let actions: [DashboardEditAction]
    let path: DashboardConfigPath
    var place: DashboardEditPlace?

    var body: some View {
        ForEach(actions, id: \.self) { action in
            if action == .delete {
                Divider()
            }
            Button(role: action == .delete ? .destructive : nil) {
                model.perform(action, at: path, in: place)
            } label: {
                Label(title(action), systemSymbol: symbol(action))
            }
        }
    }

    private func title(_ action: DashboardEditAction) -> String {
        let strings = model.strings
        return switch action {
        case .edit: strings.edit
        case .moveToView: strings.moveToView
        case .moveBack:
            switch path.itemKind {
            case .badge: strings.moveLeft
            case .section: strings.moveUp
            default: strings.moveBack
            }
        case .moveForward:
            switch path.itemKind {
            case .badge: strings.moveRight
            case .section: strings.moveDown
            default: strings.moveForward
            }
        case .changePosition: strings.changePosition
        case .changeColumn: isInSidebar ? strings.moveToMainColumn : strings.moveToSidebar
        case .duplicate: strings.duplicate
        case .copy: strings.copy
        case .cut: strings.cut
        case .paste: strings.paste
        case .convertToManual: strings.convertToManual
        case .delete: strings.delete
        }
    }

    private func symbol(_ action: DashboardEditAction) -> SFSymbol {
        switch action {
        case .edit: .pencil
        case .moveToView: .folder
        case .moveBack: path.itemKind == .badge ? .arrowLeft : .arrowUp
        case .moveForward: path.itemKind == .badge ? .arrowRight : .arrowDown
        case .changePosition: .listNumber
        case .changeColumn: isInSidebar ? .arrowLeft : .arrowRight
        case .duplicate: .plusSquareOnSquare
        case .copy: .docOnDoc
        case .cut: .scissors
        case .paste: .docOnClipboard
        case .convertToManual: .squareAndPencil
        case .delete: .trash
        }
    }

    private var isInSidebar: Bool {
        (try? model.document.value(at: path))?["view_layout"]?["position"]?.stringValue == "sidebar"
    }
}

#Preview {
    Menu("Card") {
        DashboardEditorMenuItems(
            actions: DashboardEditAction.allCases,
            path: DashboardConfigPath(string: "views/0/cards/0"),
            place: .column
        )
    }
    .dashboardEditorPreview()
}
