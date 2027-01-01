import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

/// A view of sections being edited (`hui-sections-view`): its header and badges, its sections in the
/// columns they are shown in, the button that creates one, the cards left over from another layout, and
/// its footer.
struct DashboardEditorSections: View {
    @EnvironmentObject private var model: DashboardEditorModel
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.haThemePalette) private var palette
    @Environment(\.colorScheme) private var colorScheme

    let viewIndex: Int
    let view: HADashboardView
    /// The whole width the view has, margins included.
    let width: CGFloat

    var body: some View {
        let path = DashboardConfigPath.view(viewIndex)
        let list = path.appending("sections")
        let sections = model.document.items(in: list)
        let count = (try? model.document.count(at: list)) ?? 0
        let metrics = HADashboardColumnMetrics(
            palette: palette ?? HAThemeStore.current,
            isDark: colorScheme == .dark
        )
        let columns = HADashboardColumns(width: width, maxColumns: view.maxColumns, metrics: metrics)
        // One more, for the button that creates a section.
        let wanted = sections.reduce(1) { $0 + Self.columnSpan($1) }
        let columnCount = columns.count(sectionColumns: min(columns.available, wanted), hasSidebar: false)
        VStack(spacing: metrics.rowSpacing) {
            DashboardEditorSlotCard(
                path: path.appending(["header", "card"]),
                place: .header,
                addTitle: model.strings.addTitle
            ) {
                model.addTitle(toView: viewIndex)
            }
            settings(of: .header, icon: .pageLayoutHeaderIcon)
            DashboardEditorBadges(viewIndex: viewIndex, isCentered: (view.header?.layout ?? .center) == .center)
            HADashboardGrid(
                columns: columnCount,
                columnSpacing: columns.spacing,
                rowSpacing: metrics.rowSpacing
            ) {
                ForEach(sections) { section in
                    let span = min(Self.columnSpan(section), columnCount)
                    DashboardEditorSection(section: section, count: count, columnSpan: span)
                        .haDashboardGridCell(columns: span, rows: nil)
                }
                DashboardEditorCreateSection(viewIndex: viewIndex)
                    .haDashboardGridCell(columns: 1, rows: nil)
            }
            DashboardEditorImportedCards(viewIndex: viewIndex)
            DashboardEditorSlotCard(
                path: path.appending(["footer", "card"]),
                place: .footer,
                addTitle: model.strings.addFooter
            ) {
                model.addCard(to: path.appending(["footer", "card"]))
            }
            if view.footer?.card != nil {
                settings(of: .footer, icon: .pageLayoutFooterIcon)
            }
        }
        .environment(\.dashboardViewColumns, columns.available)
        .padding(.horizontal, columns.spacing)
        .padding(.vertical, metrics.rowSpacing)
        .frame(maxWidth: columns.maximumContentWidth(count: columnCount) + columns.spacing * 2)
        .frame(maxWidth: .infinity)
    }

    /// The button that changes how the header or the footer is laid out.
    private func settings(of part: DashboardViewPart, icon: MaterialDesignIcons) -> some View {
        Button {
            model.sheet = .viewPart(part, viewIndex: viewIndex)
        } label: {
            Label {
                Text(context.strings.form.words.text("edit_view_\(part.rawValue).header"))
            } icon: {
                MaterialDesignIconsImage(icon: icon, size: 20)
            }
        }
        .buttonStyle(.haCompact(appearance: .plain))
    }

    private static func columnSpan(_ section: DashboardDocumentItem) -> Int {
        max(1, section.value["column_span"]?.intValue ?? 1)
    }
}

#Preview {
    GeometryReader { proxy in
        ScrollView {
            DashboardEditorSections(
                viewIndex: 0,
                view: HADashboardParser.view(from: DashboardEditorDemoFixtures.sectionsView),
                width: proxy.size.width
            )
        }
    }
    .dashboardEditorPreview()
}
