import HADashboardRuntimeKit
import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// The things a card's configuration lists, a row for each: dragged into order, opened on a page of
/// their own, removed; a long press offers the rest.
struct DashboardConfigItemList: View {
    @EnvironmentObject private var context: DashboardContext

    var title: String?
    let items: [DashboardConfigItem]
    @Binding var values: [HADashboardValue]
    let removeLabel: String
    var actions: DashboardConfigItemActions = []
    var onCopy: (HADashboardValue) -> Void = { _ in }
    /// What is asked before one is removed, `nil` when nothing is.
    var question: ((HADashboardValue) -> String)?
    /// The page that edits one, `nil` for one with nothing to edit.
    let destination: (Int) -> AnyView?
    @State private var removing: Int?

    private var words: DashboardFrontendWords {
        context.strings.form.words
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let title, !title.isEmpty {
                Text(title)
                    .haFont(.subheadline)
                    .haTextStyle(.secondary)
            }
            if !items.isEmpty {
                HASortableRows(count: items.count, name: { items[$0].title }, onMove: move) { index in
                    if items.indices.contains(index) {
                        row(index, items[index])
                    }
                }
            }
        }
        .alert(
            removing.flatMap { values.indices.contains($0) ? question?(values[$0]) : nil } ?? "",
            isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
            presenting: removing
        ) { index in
            Button(words.text("ui.common.delete"), role: .destructive) {
                remove(index)
            }
            Button(words.text("ui.common.cancel"), role: .cancel) {}
        }
    }

    private func row(_ index: Int, _ item: DashboardConfigItem) -> some View {
        let page = destination(index)
        return HAGroupedList {
            HStack(spacing: .zero) {
                if let page {
                    NavigationLink {
                        page
                    } label: {
                        label(item, opens: true)
                    }
                    .buttonStyle(.plain)
                } else {
                    label(item, opens: false)
                }
                HAIconButton(icon: .deleteIcon, label: "\(removeLabel): \(item.title)") {
                    askToRemove(index)
                }
            }
            .background(Color.haCardBackground)
            .contextMenu {
                menu(index)
            }
        }
    }

    private func label(_ item: DashboardConfigItem, opens: Bool) -> some View {
        HAListItemBase {
            VStack(alignment: .leading, spacing: 2) {
                HAListItemText(
                    headline: item.title,
                    supportingText: item.isProblem ? nil : item.subtitle,
                    wrapsSupportingText: true
                )
                if item.isProblem, let subtitle = item.subtitle {
                    Text(subtitle)
                        .haFont(.system(size: 12))
                        .foregroundStyle(Color.haErrorColor)
                }
            }
        } start: {
            if let icon = item.icon {
                HAListItemIcon(icon: icon)
            }
        } end: {
            if opens {
                HAListItemIcon(icon: .chevronRightIcon)
            }
        }
        .haThemedText()
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func menu(_ index: Int) -> some View {
        if !actions.isDisjoint(with: [.duplicate, .duplicateAtEnd]) {
            Button {
                guard values.indices.contains(index) else {
                    return
                }
                values.insert(values[index], at: actions.contains(.duplicate) ? index + 1 : values.count)
            } label: {
                Label(words.text("edit_card.duplicate"), systemSymbol: .plusSquareOnSquare)
            }
        }
        if actions.contains(.copy) {
            Button {
                copy(index)
            } label: {
                Label(words.text("edit_card.copy"), systemSymbol: .docOnDoc)
            }
        }
        if actions.contains(.cut) {
            Button {
                copy(index)
                remove(index)
            } label: {
                Label(words.text("edit_card.cut"), systemSymbol: .scissors)
            }
        }
        if index > 0 {
            Button {
                move(from: index, to: index - 1)
            } label: {
                Label(words.text("ui.common.move_up"), systemSymbol: .arrowUp)
            }
        }
        if index < values.count - 1 {
            Button {
                move(from: index, to: index + 1)
            } label: {
                Label(words.text("ui.common.move_down"), systemSymbol: .arrowDown)
            }
        }
        Button(role: .destructive) {
            askToRemove(index)
        } label: {
            Label(removeLabel, systemSymbol: .trash)
        }
    }

    private func move(from: Int, to: Int) {
        values = values.moving(from: from, to: to)
    }

    private func copy(_ index: Int) {
        if values.indices.contains(index) {
            onCopy(values[index])
        }
    }

    private func askToRemove(_ index: Int) {
        if question == nil {
            remove(index)
        } else {
            removing = index
        }
    }

    private func remove(_ index: Int) {
        if values.indices.contains(index) {
            values.remove(at: index)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardConfigItemList(
            title: "Features",
            items: [DashboardConfigItem(title: "Light brightness"), DashboardConfigItem(title: "Light effect")],
            values: .constant([.null, .null]),
            removeLabel: "Remove feature"
        ) { $0 == 1 ? AnyView(EmptyView()) : nil }
            .padding()
    }
    .dashboardConfigPreview(DashboardConfigPreviewCards.tile)
}
