#if !os(watchOS)
import HAIconic
import SFSafeSymbols
import SwiftUI

/// The overview of a map dashboard, in its sheet: the people, devices and zones on the map by
/// tab, and the one selected with its activity. The SwiftUI counterpart of the frontend's
/// `hui-map-overview`.
public struct HAMapOverview: View {
    /// A tab of the overview, and its rows.
    public struct Tab: Identifiable {
        public let id: String
        public let title: String
        public let items: [HAMapOverviewItem]

        public init(id: String, title: String, items: [HAMapOverviewItem]) {
            self.id = id
            self.title = title
            self.items = items
        }
    }

    /// The selected one: its name and line, what can be done, and what it did.
    public struct Detail {
        public let item: HAMapOverviewItem
        public let canGetDirections: Bool
        public let canOpenSettings: Bool
        /// `nil` while it is read.
        public let activity: [HAMapActivityEntry]?
        public let activityFailed: Bool

        public init(
            item: HAMapOverviewItem,
            canGetDirections: Bool,
            canOpenSettings: Bool,
            activity: [HAMapActivityEntry]?,
            activityFailed: Bool = false
        ) {
            self.item = item
            self.canGetDirections = canGetDirections
            self.canOpenSettings = canOpenSettings
            self.activity = activity
            self.activityFailed = activityFailed
        }
    }

    /// What its buttons and boxes are called.
    public struct Labels {
        public let back: String
        public let directions: String
        public let settings: String
        public let activity: String
        public let noActivity: String
        public let activityUnavailable: String
        public let showMore: String

        public init(
            back: String,
            directions: String,
            settings: String,
            activity: String,
            noActivity: String,
            activityUnavailable: String,
            showMore: String
        ) {
            self.back = back
            self.directions = directions
            self.settings = settings
            self.activity = activity
            self.noActivity = noActivity
            self.activityUnavailable = activityUnavailable
            self.showMore = showMore
        }
    }

    private let tabs: [Tab]
    @Binding private var selectedTab: String
    private let detail: Detail?
    private let labels: Labels
    private let onSelect: (HAMapOverviewItem) -> Void
    private let onBack: () -> Void
    private let onDirections: () -> Void
    private let onSettings: () -> Void
    @State private var showsAllActivity = false

    public init(
        tabs: [Tab],
        selectedTab: Binding<String>,
        detail: Detail?,
        labels: Labels,
        onSelect: @escaping (HAMapOverviewItem) -> Void,
        onBack: @escaping () -> Void,
        onDirections: @escaping () -> Void,
        onSettings: @escaping () -> Void
    ) {
        self.tabs = tabs
        self._selectedTab = selectedTab
        self.detail = detail
        self.labels = labels
        self.onSelect = onSelect
        self.onBack = onBack
        self.onDirections = onDirections
        self.onSettings = onSettings
    }

    /// The margin each side, which no bar at the side of the screen adds to.
    private static var horizontalMargin: CGFloat {
        DesignSystem.Spaces.two
    }

    public var body: some View {
        if let detail {
            detailView(detail)
        } else {
            listView
        }
    }

    private var currentItems: [HAMapOverviewItem] {
        (tabs.first { $0.id == selectedTab } ?? tabs.first)?.items ?? []
    }

    // MARK: - The list

    /// The people, devices or zones as the system lists them, as Find My does, under the tabs.
    private var listView: some View {
        List {
            ForEach(currentItems) { item in
                Button {
                    onSelect(item)
                } label: {
                    row(item)
                }
                .listRowBackground(Color.clear)
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        // Edge to edge, under a bar at the side of the screen too, with the same margin each side.
        .ignoresSafeArea(.container, edges: .horizontal)
        .modify { view in
            if #available(iOS 17.0, *) {
                view.contentMargins(.horizontal, Self.horizontalMargin, for: .scrollContent)
            } else {
                view
            }
        }
        .modify { view in
            if #available(iOS 26.0, *) {
                view.safeAreaBar(edge: .top, spacing: .zero) { tabBar }
            } else {
                view.safeAreaInset(edge: .top, spacing: .zero) { tabBar }
            }
        }
        .ignoresSafeArea(.container, edges: .horizontal)
    }

    /// The tabs over the list: the system's segmented control, or the one tab's name.
    @ViewBuilder
    private var tabBar: some View {
        if tabs.count > 1 {
            Picker(selection: $selectedTab) {
                ForEach(tabs) { tab in
                    Text(tab.title).tag(tab.id)
                }
            } label: {
                Text((tabs.first { $0.id == selectedTab } ?? tabs.first)?.title ?? "")
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal, DesignSystem.Spaces.two)
            .padding(.vertical, DesignSystem.Spaces.one)
        } else if let tab = tabs.first {
            Text(tab.title)
                .font(.title2.bold())
                .padding(.horizontal, DesignSystem.Spaces.two)
                .padding(.vertical, DesignSystem.Spaces.one)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func row(_ item: HAMapOverviewItem) -> some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            avatar(item.avatar, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(item.isDimmed ? Color(uiColor: .secondaryLabel) : Color(uiColor: .label))
                Text(item.supporting)
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
            .lineLimit(1)
            Spacer(minLength: .zero)
        }
        .contentShape(Rectangle())
    }

    /// What stands for a row: a round avatar, as contacts have.
    @ViewBuilder
    private func avatar(_ avatar: HAMapOverviewItem.Avatar, size: CGFloat) -> some View {
        switch avatar {
        case let .initials(text):
            Text(text)
                .font(.system(size: size * 0.4, weight: .semibold, design: .rounded))
                .foregroundStyle(Color.white)
                .frame(width: size, height: size)
                .background(Color(uiColor: .systemGray2), in: Circle())
        case let .icon(icon):
            MaterialDesignIconsImage(icon: icon, size: size * 0.5)
                .foregroundStyle(Color.white)
                .frame(width: size, height: size)
                .background(Color(uiColor: .systemGray2), in: Circle())
        case let .zone(icon, color):
            MaterialDesignIconsImage(icon: icon, size: size * 0.5)
                .foregroundStyle(ColorContrast.contrastingForeground(on: color))
                .frame(width: size, height: size)
                .background(color, in: Circle())
        }
    }

    // MARK: - The one selected

    /// The selected one as Maps shows a place: its name large, a close button, its actions as
    /// buttons across, and what it did in a section under them.
    private func detailView(_ detail: Detail) -> some View {
        List {
            Section {
                header(detail)
                if detail.canGetDirections || detail.canOpenSettings {
                    actions(detail)
                }
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            Section {
                activity(detail)
            } header: {
                Text(labels.activity)
            }
        }
        .listStyle(.insetGrouped)
        .scrollContentBackground(.hidden)
        .ignoresSafeArea(.container, edges: .horizontal)
        .modify { view in
            if #available(iOS 17.0, *) {
                view
                    .contentMargins(.top, .zero, for: .scrollContent)
                    .contentMargins(.horizontal, Self.horizontalMargin, for: .scrollContent)
            } else {
                view
            }
        }
    }

    private func header(_ detail: Detail) -> some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.oneAndHalf) {
            avatar(detail.item.avatar, size: 44)
            VStack(alignment: .leading, spacing: 2) {
                Text(detail.item.name)
                    .font(.title2.bold())
                    .lineLimit(2)
                Text(detail.item.supporting)
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .lineLimit(1)
            }
            Spacer(minLength: .zero)
            closeButton
        }
        .listRowInsets(EdgeInsets(
            top: DesignSystem.Spaces.one,
            leading: .zero,
            bottom: DesignSystem.Spaces.one,
            trailing: .zero
        ))
    }

    /// Maps' round close button, on glass where the system has it: back to the list.
    @ViewBuilder
    private var closeButton: some View {
        let button = Button(action: onBack) {
            Image(systemSymbol: .xmark)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color(uiColor: .label))
                .frame(width: 32, height: 32)
        }
        .accessibilityLabel(Text(labels.back))
        if #available(iOS 26.0, *) {
            button
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
        } else {
            button
                .buttonStyle(.borderless)
                .background(Color(uiColor: .tertiarySystemFill), in: Circle())
        }
    }

    /// Directions first and filled, as Maps has it, then Settings.
    private func actions(_ detail: Detail) -> some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            if detail.canGetDirections {
                Button(action: onDirections) {
                    Label(labels.directions, systemSymbol: .arrowTriangleTurnUpRightDiamondFill)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
            }
            if detail.canOpenSettings {
                Button(action: onSettings) {
                    Label(labels.settings, systemSymbol: .gearshape)
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.bordered)
            }
        }
        .labelStyle(.titleAndIcon)
        .lineLimit(1)
        .minimumScaleFactor(0.8)
        .controlSize(.large)
        .buttonBorderShape(.roundedRectangle(radius: 14))
        .listRowInsets(EdgeInsets(
            top: DesignSystem.Spaces.half,
            leading: .zero,
            bottom: DesignSystem.Spaces.one,
            trailing: .zero
        ))
    }

    @ViewBuilder
    private func activity(_ detail: Detail) -> some View {
        if detail.activityFailed {
            Text(labels.activityUnavailable)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
        } else if let entries = detail.activity {
            if entries.isEmpty {
                Text(labels.noActivity)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            } else {
                ForEach(showsAllActivity ? entries : Array(entries.prefix(5))) { entry in
                    HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                        if let avatar = entry.avatar {
                            self.avatar(avatar, size: 32)
                        } else {
                            Image(systemSymbol: .clock)
                                .font(.subheadline)
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                                .frame(width: 32, height: 32)
                                .background(Color(uiColor: .tertiarySystemFill), in: Circle())
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(entry.title)
                            Text(entry.line)
                                .font(.subheadline)
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                        }
                    }
                    .accessibilityElement(children: .combine)
                }
                if entries.count > 5, !showsAllActivity {
                    Button(labels.showMore) {
                        showsAllActivity = true
                    }
                }
            }
        } else {
            ProgressView()
                .frame(maxWidth: .infinity)
        }
    }
}

private let previewLabels = HAMapOverview.Labels(
    back: "Back",
    directions: "Directions",
    settings: "Settings",
    activity: "Activity",
    noActivity: "No recent activity",
    activityUnavailable: "Activity couldn't be loaded",
    showMore: "Show more"
)

#Preview("Lists") {
    HAMapOverview(
        tabs: [
            .init(id: "people", title: "People", items: [
                HAMapOverviewItem(id: "1", name: "Me", supporting: "Home · 5 min. ago", avatar: .initials("BP")),
                HAMapOverviewItem(
                    id: "2",
                    name: "Anne",
                    supporting: "Unknown · 1 hr. ago",
                    avatar: .initials("A"),
                    isDimmed: true
                ),
            ]),
            .init(id: "zones", title: "Zones", items: [
                HAMapOverviewItem(id: "3", name: "Home", supporting: "1 person", avatar: .zone(.homeIcon, .haPrimary)),
            ]),
        ],
        selectedTab: .constant("people"),
        detail: nil,
        labels: previewLabels,
        onSelect: { _ in },
        onBack: {},
        onDirections: {},
        onSettings: {}
    )
}

#Preview("Detail") {
    HAMapOverview(
        tabs: [],
        selectedTab: .constant("people"),
        detail: .init(
            item: HAMapOverviewItem(id: "2", name: "Anne", supporting: "Away · 5 min. ago", avatar: .initials("A")),
            canGetDirections: true,
            canOpenSettings: true,
            activity: [
                HAMapActivityEntry(id: "a", title: "Away", line: "6:02 PM · 5 minutes ago"),
                HAMapActivityEntry(
                    id: "b",
                    title: "Home",
                    line: "8:15 AM · 10 hours ago",
                    avatar: .zone(.homeIcon, .haPrimary)
                ),
            ]
        ),
        labels: previewLabels,
        onSelect: { _ in },
        onBack: {},
        onDirections: {},
        onSettings: {}
    )
}

extension HAMapOverview: FrontendComponent {
    public static var frontendComponentName: String { "hui-map-overview" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
