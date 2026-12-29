import SFSafeSymbols
import Shared
import SwiftUI

/// Edits the list the tab bar is laid out from. A swipe hides a dashboard; the order is changed after
/// tapping Edit, which shows the handles and which of them are the tabs.
struct NativeTabBarCustomizeView: View {
    private enum Constants {
        static let hiddenRowOpacity: Double = 0.6
    }

    @ObservedObject var viewModel: NativeTabBarViewModel
    @State private var editMode: EditMode

    init(viewModel: NativeTabBarViewModel, editMode: EditMode = .inactive) {
        self.viewModel = viewModel
        self._editMode = State(initialValue: editMode)
    }

    var body: some View {
        List {
            Section {
                ForEach(viewModel.tabItems + viewModel.moreItems) { item in
                    HStack(spacing: DesignSystem.Spaces.one) {
                        NativeTabBarItemLabel(
                            item: item,
                            server: viewModel.sidebar.server,
                            user: viewModel.sidebar.user,
                            accentColor: viewModel.pageTint
                        )
                        if editMode.isEditing,
                           let index = viewModel.tabItems.firstIndex(where: { $0.id == item.id }) {
                            Spacer(minLength: 0)
                            Text(L10n.TabBar.Customize.tabNumberD(index + 1))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(viewModel.pageTint)
                                .padding(.horizontal, DesignSystem.Spaces.one)
                                .padding(.vertical, DesignSystem.Spaces.micro)
                                .background(Capsule().fill(Color.haPrimaryLightFill))
                        }
                    }
                    .swipeActions(edge: .trailing) {
                        if viewModel.canHide(item) {
                            Button(L10n.TabBar.Customize.hide, role: .destructive) {
                                viewModel.hide(item)
                            }
                        }
                    }
                }
                .onMove { source, destination in
                    viewModel.moveItems(fromOffsets: source, toOffset: destination)
                }
            } header: {
                Text(L10n.TabBar.Customize.DashboardsSection.header)
            } footer: {
                Text(
                    editMode.isEditing
                        ? L10n.TabBar.Customize.DashboardsSection.footerFourTabs
                        : L10n.TabBar.Customize.DashboardsSection.footerSwipeToHide
                )
            }

            if !viewModel.hiddenItems.isEmpty {
                Section {
                    ForEach(viewModel.hiddenItems) { item in
                        HStack(spacing: DesignSystem.Spaces.one) {
                            Button {
                                viewModel.show(item)
                            } label: {
                                Image(systemSymbol: .plusCircleFill)
                                    .font(.title3)
                                    .foregroundStyle(Color.green)
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(L10n.TabBar.Customize.show)
                            NativeTabBarItemLabel(
                                item: item,
                                server: viewModel.sidebar.server,
                                user: viewModel.sidebar.user,
                                accentColor: viewModel.pageTint
                            )
                            .opacity(Constants.hiddenRowOpacity)
                        }
                    }
                } header: {
                    Text(L10n.TabBar.Customize.HiddenSection.header)
                } footer: {
                    Text(L10n.TabBar.Customize.HiddenSection.footer)
                }
            }
        }
        .animation(
            DesignSystem.Animation.easeInOutFaster,
            value: viewModel.tabItems.map(\.id) + viewModel.moreItems.map(\.id) + viewModel.hiddenItems.map(\.id)
        )
        .navigationTitle(L10n.TabBar.Customize.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                EditButton()
            }
        }
        .environment(\.editMode, $editMode)
    }
}

#Preview {
    NavigationStack {
        NativeTabBarCustomizeView(viewModel: .preview(hiddenPanelPaths: ["logbook"]))
    }
}

#Preview("Editing") {
    NavigationStack {
        NativeTabBarCustomizeView(viewModel: .preview(hiddenPanelPaths: ["logbook"]), editMode: .active)
    }
}
