import HADashboardRuntimeKit
import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The views of a dashboard being edited, as tabs (`hui-root` in edit mode): every view, subviews too.
/// The one that is open has a menu that edits, moves and deletes it; tabs can be dragged, and the last
/// button adds a view.
struct DashboardEditorTabs: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @ObservedObject var session: DashboardEditSession

    var body: some View {
        let views = session.document.views
        ScrollViewReader { reader in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: .zero) {
                    ForEach(Array(views.enumerated()), id: \.offset) { index, view in
                        tab(view, index: index, count: views.count)
                    }
                    Button {
                        model.sheet = .view(index: nil)
                    } label: {
                        MaterialDesignIconsImage(icon: .plusIcon, size: 24)
                            .haTextStyle(.primary)
                            .padding(DesignSystem.Spaces.oneAndHalf)
                            .contentShape(Rectangle())
                    }
                    .accessibilityLabel(model.strings.addView)
                }
            }
            .onAppear {
                reader.scrollTo(session.viewIndex)
            }
            .onChange(of: session.viewIndex) { index in
                withAnimation {
                    reader.scrollTo(index)
                }
            }
        }
        .background(.bar)
    }

    private func tab(_ view: HADashboardValue, index: Int, count: Int) -> some View {
        let isActive = index == session.viewIndex
        return HStack(spacing: .zero) {
            HATab(item(view, index: index), isActive: isActive) {
                session.openView(index)
            }
            if isActive {
                Menu {
                    menu(index: index, count: count)
                } label: {
                    MaterialDesignIconsImage(icon: .pencilIcon, size: 20)
                        .haTextStyle(.primary)
                        .padding(DesignSystem.Spaces.oneAndHalf)
                        .contentShape(Rectangle())
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(model.strings.editView)
                .accessibilityAddTraits(.isButton)
            }
        }
        .dashboardMovable(model.dragged(.view(index)))
        .dashboardMoveDestination { dropped in
            model.drop(dropped, on: .item(.view(index)))
        }
        .id(index)
    }

    @ViewBuilder
    private func menu(index: Int, count: Int) -> some View {
        Button {
            model.sheet = .view(index: index)
        } label: {
            Label(model.strings.editView, systemSymbol: .pencil)
        }
        if index > 0 {
            Button {
                model.moveView(from: index, to: index - 1)
            } label: {
                Label(model.strings.moveViewLeft, systemSymbol: .arrowLeft)
            }
        }
        if index < count - 1 {
            Button {
                model.moveView(from: index, to: index + 1)
            } label: {
                Label(model.strings.moveViewRight, systemSymbol: .arrowRight)
            }
        }
        Button {
            model.sheet = .move(.view(index))
        } label: {
            Label(model.strings.moveToDashboard, systemSymbol: .folder)
        }
        Divider()
        Button(role: .destructive) {
            model.question = .deleteView(index)
        } label: {
            Label(model.strings.deleteView, systemSymbol: .trash)
        }
    }

    private func item(_ view: HADashboardValue, index: Int) -> HATabItem {
        let title = [view["title"]?.stringValue, view["path"]?.stringValue].compactMap { $0 }.first { !$0.isEmpty }
        let icon = view["icon"]?.stringValue.map {
            MaterialDesignIcons(serversideValueNamed: $0, fallback: .viewDashboardIcon)
        }
        return HATabItem(id: String(index), name: title ?? model.strings.unnamedView, icon: icon)
    }
}

#Preview {
    let model = DashboardEditorDemoFixtures.model()
    return DashboardEditorTabs(session: model.session)
        .dashboardEditorPreview(model)
}
