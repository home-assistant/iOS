import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// A section of a view being edited (`hui-section-edit-mode` around `hui-grid-section`): its cards on
/// its grid, the button that adds one, and its own menu. It is dragged by its handle. One that a strategy
/// fills is shown as the strategy fills it.
struct DashboardEditorSection: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext
    @State private var isTargeted = false

    let section: DashboardDocumentItem
    /// How many sections the view has.
    let count: Int
    /// How many of the view's columns it spans.
    let columnSpan: Int

    var body: some View {
        if isAutomatic {
            // What a strategy writes is not there to be edited, nor to drop a card in: only another section,
            // in its place.
            frame
                .dashboardMoveDestination { dropped in
                    model.drop(dropped, on: .item(section.path))
                } isTargeted: { isTargeted = $0 }
                .opacity(isTargeted ? DashboardEditorMetrics.targetedOpacity : 1)
        } else {
            frame
                .dashboardMoveDestination { dropped in
                    model.drop(dropped, on: .item(section.path)) || model.drop(dropped, on: .end(ofList: cardsPath))
                } isTargeted: { isTargeted = $0 }
                .opacity(isTargeted ? DashboardEditorMetrics.targetedOpacity : 1)
        }
    }

    private var isAutomatic: Bool {
        DashboardSectionGenerator.isAutomatic(section.value)
    }

    private var cardsPath: DashboardConfigPath {
        section.path.appending("cards")
    }

    private var frame: some View {
        HASectionEditFrame(isAutomatic: isAutomatic) {
            if isAutomatic {
                automatic
            } else {
                grid
            }
        } toolbar: {
            MaterialDesignIconsImage(icon: .dragHorizontalVariantIcon, size: 20)
                .padding(DesignSystem.Spaces.one)
                .contentShape(Rectangle())
                .dashboardMovable(model.dragged(section.path))
                .accessibilityHidden(true)
            Menu {
                DashboardEditorMenuItems(
                    actions: DashboardEditMenu.section(
                        index: section.path.index ?? 0,
                        count: count,
                        canPaste: model.clipboard.section != nil,
                        isAutomatic: isAutomatic
                    ),
                    path: section.path
                )
            } label: {
                MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 20)
                    .padding(DesignSystem.Spaces.one)
                    .contentShape(Rectangle())
            }
            .accessibilityLabel(model.strings.moreOptions)
        }
    }

    @ViewBuilder
    private var automatic: some View {
        if let drawn = DashboardSectionGenerator(context: context).drawn(section.value) {
            DashboardSectionPreview(section: drawn, columnSpan: columnSpan)
                .allowsHitTesting(false)
        } else {
            HAAlertView(model.strings.automaticSection, icon: .autoFixIcon)
        }
    }

    private var grid: some View {
        let cards = model.document.items(in: cardsPath)
        let count = (try? model.document.count(at: cardsPath)) ?? 0
        return HADashboardGrid(columns: HADashboardGrid.sectionColumns * columnSpan) {
            if let title {
                DashboardEditorSectionTitle(path: section.path, title: title)
                    .dashboardGridCell(for: title)
            }
            ForEach(cards) { item in
                let card = HADashboardParser.card(from: item.value)
                DashboardEditorCard(item: item, card: card, place: .section, count: count)
                    .dashboardGridCell(for: card)
            }
            HAAddCardButton(model.strings.addCard) {
                model.addCard(to: cardsPath)
            }
            .dashboardMoveDestination { dropped in
                model.drop(dropped, on: .end(ofList: cardsPath)) || model.drop(dropped, on: .item(section.path))
            }
            .haDashboardGridCell(columns: DashboardEditorMetrics.addCardColumns, rows: 1)
        }
    }

    /// The heading a section made before headings were cards is drawn with.
    private var title: HADashboardCard? {
        guard let title = section.value["title"]?.stringValue, !title.isEmpty else {
            return nil
        }
        return HADashboardParser.card(from: ["type": "heading", "heading": .string(title)])
    }
}

#Preview {
    ScrollView {
        DashboardEditorSection(
            section: DashboardDocumentItem(
                path: DashboardConfigPath(string: "views/0/sections/0"),
                value: DashboardEditorDemoFixtures.sectionsView["sections"]?.arrayValue?.first ?? .null
            ),
            count: 2,
            columnSpan: 1
        )
        .padding()
    }
    .dashboardEditorPreview()
}
