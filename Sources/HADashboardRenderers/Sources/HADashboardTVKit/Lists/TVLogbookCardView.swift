#if os(tvOS)
import SwiftUI

/// The `logbook` card: what a set of entities did over the last hours, newest first. Selecting it opens
/// all of it.
struct TVLogbookCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @State private var events: [HADashboardValue]?
    @State private var isOpen = false
    /// The entity whose details are open over all that happened.
    @State private var openEntity: String?

    let card: HADashboardLogbookCard

    /// As many as fit on a card half the screen wide.
    private static let shownRows = 5
    /// How many are opened: a day of a busy home is hundreds.
    private static let openRows = 100

    var body: some View {
        let rows = rows
        Button {
            isOpen = true
        } label: {
            VStack(alignment: .leading, spacing: 20) {
                if let title = card.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                }
                if rows.isEmpty {
                    TVCardText(text: events == nil ? " " : context.strings.logbookEmpty, isSecondary: true)
                        .font(.system(size: 27))
                }
                ForEach(Array(rows.prefix(Self.shownRows).enumerated()), id: \.offset) { _, row in
                    TVLogbookRowView(row: row)
                }
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(TVCardButtonStyle(focus: .border))
        .accessibilityElement(children: .combine)
        .task(id: card.entities) {
            while !Task.isCancelled {
                events = await context.loadLogbook(card.entities, card.hoursToShow)
                try? await Task.sleep(for: .seconds(60))
            }
        }
        .fullScreenCover(isPresented: $isOpen) {
            opened(rows)
                .entityDetails(of: $openEntity)
                .environmentObject(context)
                .environment(\.dashboardTheme, theme)
        }
    }

    private func opened(_ rows: [LogbookRow]) -> some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 20) {
                if let title = card.title {
                    TVCardText(text: title)
                        .font(.system(size: 48, weight: .bold))
                }
                if rows.isEmpty {
                    TVPanel {
                        TVCardText(text: context.strings.logbookEmpty, isSecondary: true)
                            .font(.system(size: 27))
                    }
                }
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    Button {
                        openEntity = row.entityId
                    } label: {
                        TVLogbookRowView(row: row)
                            .padding(.horizontal, TVDashboardMetrics.cardPadding)
                            .frame(minHeight: 100)
                    }
                    .buttonStyle(TVCardButtonStyle())
                }
            }
            .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
            .padding(.vertical, TVDashboardMetrics.verticalMargin)
        }
        .background { TVDashboardBackground() }
    }

    private var rows: [LogbookRow] {
        (events ?? []).prefix(Self.openRows).compactMap { LogbookRow(entry: $0, context: context, userNames: [:]) }
    }
}
#endif
