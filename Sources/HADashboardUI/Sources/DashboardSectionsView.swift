import SwiftUI

/// A `sections` view: its header, its sections in columns and, on a wide screen, its sidebar. The
/// app's side of the frontend's `hui-sections-view`.
struct DashboardSectionsView: View {
    @EnvironmentObject private var context: DashboardContext
    /// On a narrow screen, whether the view's named sidebar is showing in place of its sections.
    @State private var showsSidebar = false

    let view: HADashboardView
    /// The whole width the view has to lay itself out in, margins included.
    let width: CGFloat

    var body: some View {
        let columns = HADashboardColumns(width: width, maxColumns: view.maxColumns)
        // Sections are shown or hidden by the screen's width in every generated dashboard. A
        // section hidden by an entity's state is settled when the view is laid out, and follows
        // the state the next time it is.
        let conditions = context.conditionContext(viewColumns: columns.available)
        let sections = view.sections.filter { !$0.isDisabled && $0.visibility.areMet(in: conditions) }
        let sidebarSections = view.sidebar.flatMap { sidebar in
            sidebar.visibility.areMet(in: conditions) ? sidebar.sections.filter { !$0.isDisabled } : nil
        } ?? []
        let hasSidebar = !sidebarSections.isEmpty
        let sectionColumns = min(columns.available, sections.reduce(0) { $0 + $1.columnSpan })
        let columnCount = columns.count(sectionColumns: sectionColumns, hasSidebar: hasSidebar)
        // The sidebar is a column of its own beside the content, unless there is only one column,
        // where it goes under it.
        let isStacked = columns.available <= 1
        let contentColumns = hasSidebar && !isStacked ? max(1, columnCount - 1) : columnCount
        // In one column a sidebar with a name is the other half of a switch, as in the frontend:
        // the view shows its own sections or the sidebar's, not one under the other.
        let switchLabels: (content: String, sidebar: String)? = {
            guard isStacked, hasSidebar, let content = view.sidebar?.contentLabel,
                  let sidebar = view.sidebar?.sidebarLabel else {
                return nil
            }
            return (content, sidebar)
        }()
        let needingMargin = DashboardSectionBackgroundAlignment.sectionsNeedingMargin(
            sections.map { ($0.columnSpan, $0.background != nil) },
            columnCount: contentColumns
        )
        let showsContent = switchLabels == nil || !showsSidebar
        let showsSidebarSections = hasSidebar && (switchLabels == nil || showsSidebar)

        VStack(spacing: HADashboardColumns.rowSpacing) {
            if let switchLabels {
                Picker(switchLabels.content, selection: $showsSidebar) {
                    Text(switchLabels.content).tag(false)
                    Text(switchLabels.sidebar).tag(true)
                }
                .pickerStyle(.segmented)
            }
            DashboardViewHeaderView(view: view)
                // A first section that opens with a heading comes closer to the header than the
                // web's row gap: the heading carries the air of its own band above it, and the
                // badges read as part of the page's top rather than a section of their own.
                .padding(
                    .bottom,
                    hasHeader && opensWithHeading(shownSections(sections, conditions: conditions))
                        ? Self.headerGapReduction
                        : .zero
                )
            HADashboardGrid(
                columns: isStacked ? 1 : columnCount,
                columnSpacing: columns.spacing,
                rowSpacing: HADashboardColumns.rowSpacing
            ) {
                HADashboardGrid(
                    columns: contentColumns,
                    columnSpacing: columns.spacing,
                    rowSpacing: HADashboardColumns.rowSpacing
                ) {
                    ForEach(Array((showsContent ? sections : []).enumerated()), id: \.element.id) { index, section in
                        let span = min(section.columnSpan, contentColumns)
                        DashboardSectionView(
                            section: section,
                            columnSpan: span,
                            alignsWithBackground: needingMargin.contains(index)
                        )
                        .haDashboardGridCell(columns: span, rows: nil)
                    }
                }
                .haDashboardGridCell(columns: isStacked ? 1 : contentColumns, rows: nil)
                if showsSidebarSections {
                    VStack(spacing: HADashboardColumns.rowSpacing) {
                        ForEach(sidebarSections) { section in
                            DashboardSectionView(section: section, columnSpan: 1)
                        }
                    }
                    .haDashboardGridCell(columns: 1, rows: nil)
                }
            }
        }
        .environment(\.dashboardViewColumns, columns.available)
        .padding(.horizontal, columns.spacing)
        .padding(.vertical, HADashboardColumns.rowSpacing)
        // Columns stop growing at their maximum width; past it the view centers.
        .frame(maxWidth: columns.maximumContentWidth(count: columnCount) + columns.spacing * 2)
        .frame(maxWidth: .infinity)
    }

    /// Whether the view shows anything above its sections: a card or a badge it can draw.
    private var hasHeader: Bool {
        view.header?.card != nil || view.badges.contains { badge in
            if case .unknown = badge.content {
                return false
            }
            return true
        }
    }

    /// Whether the first section shown starts with a heading.
    /// The sections showing now: a section whose cards all have conditions shows while one of
    /// them holds (``DashboardSectionView``).
    private func shownSections(
        _ sections: [HADashboardSection],
        conditions: HADashboardConditionContext
    ) -> [HADashboardSection] {
        sections.filter { section in
            DashboardSectionView.cardConditions(section.cards).map { alternatives in
                alternatives.contains { $0.areMet(in: conditions) }
            } ?? true
        }
    }

    /// Whether the first section showing opens with a heading drawn on the page. One in a section
    /// with a background is inside its panel, and the panel keeps the web's row gap above it.
    private func opensWithHeading(_ sections: [HADashboardSection]) -> Bool {
        guard let section = sections.first, section.background == nil,
              let card = section.cards.first, case .heading = card.content else {
            return false
        }
        return true
    }

    /// What the gap under the header gives back of the row gap: 8 points are left.
    private static var headerGapReduction: CGFloat {
        DesignSystem.Spaces.one - HADashboardColumns.rowSpacing
    }
}

#Preview("Phone") {
    ScrollView {
        DashboardSectionsView(view: DashboardPreviewFixtures.overview, width: 390)
    }
    .environmentObject(DashboardPreviewFixtures.context)
}

#Preview("Wide") {
    ScrollView {
        DashboardSectionsView(view: DashboardPreviewFixtures.overview, width: 1100)
    }
    .frame(width: 1100)
    .environmentObject(DashboardPreviewFixtures.context)
}
