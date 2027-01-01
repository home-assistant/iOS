import HAKit
import SwiftUI

/// The details of one entry of the activity: what it is about, from what state to what, when,
/// and what happened that led to it. The app's side of the frontend's `dialog-logbook-detail`.
public struct DashboardLogbookEntryDetails: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    @Environment(\.dashboardMoreInfoPush) private var push
    @State private var previousState: String?
    @State private var chain: [HADashboardValue]?
    @State private var hasFailed = false

    private let entry: HADashboardValue
    private let now: Date
    private let isPushed: Bool

    /// - Parameter isPushed: whether it is pushed onto a navigation stack, as from a row of an
    ///   entity's details, rather than presented on its own with a close button.
    public init(entry: HADashboardValue, now: Date, isPushed: Bool = false) {
        self.entry = entry
        self.now = now
        self.isPushed = isPushed
    }

    public var body: some View {
        let row = LogbookRow(
            entry: entry,
            context: context,
            userNames: LogbookCause.userNames(in: context.states.all)
        )
        Group {
            if isPushed {
                content(row: row)
            } else {
                NavigationStack {
                    content(row: row)
                        .toolbar {
                            ToolbarItem(placement: .cancellationAction) {
                                CloseButton()
                            }
                        }
                }
                .haSoftTopEdge()
            }
        }
        .task {
            await load(row: row)
        }
    }

    private func content(row: LogbookRow?) -> some View {
        let userNames = LogbookCause.userNames(in: context.states.all)
        return ScrollView {
            if let row {
                HALogbookDetails(
                    subject: HALogbookDetails.Subject(
                        name: row.subject,
                        context: row.context,
                        icon: context.logbookIcon(of: row) ?? .puzzleIcon,
                        isTappable: row.entityId.flatMap(context.states.entity) != nil
                    ),
                    change: change(of: row),
                    time: context.presenter.dateTimeWithSecondsText(row.when),
                    relativeTime: Self.relative(row.when, now: now, locale: context.presenter.language),
                    chain: chain.map { chainItems(row: row, rows: $0, userNames: userNames) },
                    hasFailed: hasFailed,
                    labels: HALogbookDetails.Labels(
                        state: context.strings.logbookDetailsState,
                        event: context.strings.logbookDetailsEvent,
                        time: context.strings.logbookDetailsTime,
                        whatHappened: context.strings.logbookDetailsWhatHappened,
                        noCause: context.strings.logbookDetailsNoCause,
                        failed: context.strings.logbookDetailsFailed
                    ),
                    onOpenSubject: { row.entityId.map(openDetails(ofEntity:)) },
                    onOpenStep: { item in openDetails(of: item.id) }
                )
                .padding(DesignSystem.Spaces.two)
            }
        }
        .navigationTitle(context.strings.logbookDetailsTitle)
        .navigationBarTitleDisplayMode(.inline)
    }

    // MARK: - Facts

    /// What the entry says: its state, from the one before when that differs, or its message.
    private func change(of row: LogbookRow) -> HALogbookDetails.Change? {
        guard let value = row.value, !value.isEmpty else {
            return nil
        }
        guard row.category == .entity else {
            return .event(value)
        }
        let old = previousState.flatMap { previous -> String? in
            guard previous != row.state, let entityId = row.entityId,
                  let entity = context.states.entity(entityId) else {
                return nil
            }
            return context.presenter.stateName(previous, of: entity)
        }
        return .state(old: old, new: value)
    }

    private static func relative(_ date: Date, now: Date, locale: Locale) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = locale
        return formatter.localizedString(for: date, relativeTo: now).leadingCapitalized
    }

    // MARK: - What happened

    /// `resolveLogbookChain` and `ha-logbook-chain`: what started it, the run, and its own rows,
    /// cause first.
    private func chainItems(
        row: LogbookRow,
        rows: [HADashboardValue],
        userNames: [String: String]
    ) -> [HALogbookChainItem] {
        let parsed = rows.enumerated().compactMap { index, value in
            LogbookRow(entry: value, context: context, userNames: userNames).map { (index, $0) }
        }
        let runRow = parsed.first { $0.1.category == .automation }?.1
        var items: [HALogbookChainItem] = []
        // What started it.
        if let runRow {
            if row.category != .automation, let cause = row.cause, cause.kind == .user, runRow.cause?.kind != .user {
                items.append(originItem(cause))
            }
            if let cause = runRow.cause {
                items.append(originItem(cause))
            }
        } else if let cause = row.cause {
            if cause.kind == .automation || cause.kind == .script {
                items.append(HALogbookChainItem(
                    id: "run",
                    name: cause.name,
                    value: cause.kind == .script ? context.strings.logbookRan : context.strings.logbookTriggered,
                    color: FrontendColors.lightBlueColor.color,
                    icon: cause.kind.icon,
                    isRun: true
                ))
            } else {
                items.append(originItem(cause))
            }
        }
        // The run, and the entry's own rows.
        let firstOwn = parsed.first { $0.1.entityId == row.entityId && $0.1.category == row.category }?.1.when
        for (index, step) in parsed {
            let isOwn = step.entityId == row.entityId && step.category == row.category
            let isEarlierRun = step.category == .automation && (firstOwn.map { step.when <= $0 } ?? true)
            guard isOwn || isEarlierRun else {
                continue
            }
            items.append(HALogbookChainItem(
                id: "row-\(index)|\(step.entityId ?? "")",
                name: step.subject,
                secondary: step.context,
                value: step.value,
                time: context.presenter.timeWithSecondsText(step.when),
                color: context.logbookColor(of: step),
                icon: context.logbookIcon(of: step),
                isRun: step.category == .automation,
                isTappable: step.entityId.flatMap(context.states.entity) != nil
            ))
        }
        if items.isEmpty || !items.contains(where: { $0.id.hasPrefix("row-") }) {
            items.append(HALogbookChainItem(
                id: "row-entry|\(row.entityId ?? "")",
                name: row.subject,
                secondary: row.context,
                value: row.value,
                time: context.presenter.timeWithSecondsText(row.when),
                color: context.logbookColor(of: row),
                icon: context.logbookIcon(of: row),
                isRun: row.category == .automation,
                isTappable: row.entityId.flatMap(context.states.entity) != nil
            ))
        }
        return items
    }

    private func originItem(_ cause: LogbookCause) -> HALogbookChainItem {
        HALogbookChainItem(
            id: "origin-\(cause.kind.rawValue)-\(cause.name)",
            name: cause.name.isEmpty ? context.strings.logbookScheduled : cause.name,
            color: FrontendColors.secondaryTextColor.color,
            icon: cause.kind.icon ?? cause.domain.flatMap(Domain.init(rawValue:)).map(context.describer.domainIcon)
                ?? .puzzleIcon,
            initials: cause.kind == .user ? LogbookCause.initials(of: cause.name) : nil
        )
    }

    // MARK: - Reading

    private func load(row: LogbookRow?) async {
        async let previous: String? = {
            guard let row, row.category == .entity, let entityId = row.entityId else {
                return nil
            }
            return await context.loadPreviousState(entityId, row.when)
        }()
        let contextId = entry["context_id"]?.stringValue
        var rows: [HADashboardValue] = [entry]
        if let contextId, let row {
            if let found = await context.loadLogbookContext(contextId, row.when) {
                rows = found.isEmpty ? [entry] : found
            } else {
                hasFailed = true
            }
        }
        previousState = await previous
        chain = rows
    }

    /// Opens an entity's details in place of this one, as the frontend does.
    private func openDetails(of itemId: String) {
        guard let entityId = itemId.split(separator: "|").last.map(String.init), !entityId.isEmpty else {
            return
        }
        openDetails(ofEntity: entityId)
    }

    private func openDetails(ofEntity entityId: String) {
        // A row with a chevron pushes: within an entity's details, the other entity's details go
        // onto the same stack, as the frontend's dialog opens them in itself.
        if let push {
            push(DashboardMoreInfoDestination(entityId: entityId, route: nil))
            return
        }
        dismiss()
        Task { @MainActor in
            try? await Task.sleep(for: .milliseconds(400))
            context.run(.moreInfo(entityId: entityId))
        }
    }
}

#Preview {
    DashboardLogbookEntryDetails(
        entry: ["entity_id": "light.kitchen", "state": "on", "when": .number(Date().timeIntervalSince1970 - 300)],
        now: Date()
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
