#if !os(watchOS)
import HAIconic
import SwiftUI

/// The overview of a map dashboard, in its drawer: the people, devices and zones on the map by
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

    public var body: some View {
        if let detail {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    header(detail)
                    activity(detail)
                }
                .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                .padding(.bottom, DesignSystem.Spaces.oneAndHalf)
            }
        } else {
            VStack(spacing: DesignSystem.Spaces.one) {
                if tabs.count > 1 {
                    segmented
                } else if let tab = tabs.first {
                    Text(tab.title)
                        .font(.system(size: 16, weight: .medium))
                        .padding(.vertical, DesignSystem.Spaces.one)
                        .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                ScrollView {
                    LazyVStack(spacing: .zero) {
                        ForEach((tabs.first { $0.id == selectedTab } ?? tabs.first)?.items ?? []) { item in
                            Button {
                                onSelect(item)
                            } label: {
                                row(item)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
        }
    }

    // MARK: - Tabs

    /// The segmented control: a neutral track with the selected tab on a raised pill.
    private var segmented: some View {
        HStack(spacing: DesignSystem.Spaces.half) {
            ForEach(tabs) { tab in
                let isSelected = tab.id == selectedTab
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = tab.id
                    }
                } label: {
                    Text(tab.title)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(isSelected ? Color(uiColor: .label) : Color(uiColor: .secondaryLabel))
                        .padding(.vertical, DesignSystem.Spaces.one)
                        .frame(maxWidth: .infinity)
                        .background {
                            if isSelected {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.haCardBackground)
                                    .shadow(color: .black.opacity(0.1), radius: 1.5, y: 1)
                            }
                        }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(DesignSystem.Spaces.half)
        .background(Color.haNeutralQuietFill, in: RoundedRectangle(cornerRadius: 12))
    }

    private func row(_ item: HAMapOverviewItem) -> some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            avatar(item.avatar, size: 48)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 16, weight: .medium))
                    .lineLimit(1)
                Text(item.supporting)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .lineLimit(1)
            }
            .foregroundStyle(item.isDimmed ? Color(uiColor: .secondaryLabel) : Color(uiColor: .label))
            Spacer(minLength: .zero)
        }
        .padding(.horizontal, DesignSystem.Spaces.one)
        .padding(.vertical, DesignSystem.Spaces.one)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func avatar(_ avatar: HAMapOverviewItem.Avatar, size: CGFloat) -> some View {
        let shape = RoundedRectangle(cornerRadius: 12)
        switch avatar {
        case let .initials(text):
            Text(text)
                .font(.system(size: size / 3, weight: .medium))
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .frame(width: size, height: size)
                .background(Color.haNeutralQuietFill, in: shape)
        case let .icon(icon):
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .frame(width: size, height: size)
                .background(Color.haNeutralQuietFill, in: shape)
        case let .zone(icon, color):
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(ColorContrast.contrastingForeground(on: color))
                .frame(width: size, height: size)
                .background(color, in: shape)
        }
    }

    // MARK: - Detail

    private func header(_ detail: Detail) -> some View {
        HStack(spacing: DesignSystem.Spaces.half) {
            iconButton(.arrowLeftIcon, label: labels.back, action: onBack)
            VStack(alignment: .leading, spacing: 2) {
                Text(detail.item.name)
                    .font(.system(size: 16, weight: .medium))
                    .lineLimit(1)
                Text(detail.item.supporting)
                    .font(.system(size: 12))
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .lineLimit(1)
            }
            Spacer(minLength: .zero)
            if detail.canGetDirections {
                iconButton(.directionsIcon, label: labels.directions, action: onDirections)
            }
            if detail.canOpenSettings {
                iconButton(.cogOutlineIcon, label: labels.settings, action: onSettings)
            }
        }
        .padding(.vertical, DesignSystem.Spaces.half)
        .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
        .background(Color.haNeutralQuietFill, in: RoundedRectangle(cornerRadius: 12))
    }

    private func iconButton(_ icon: MaterialDesignIcons, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(Color(uiColor: .label))
                .frame(width: 40, height: 40)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }

    private func activity(_ detail: Detail) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                MaterialDesignIconsImage(icon: .historyIcon, size: 24)
                    .foregroundStyle(Color.haPrimary)
                    .frame(width: 48, height: 48)
                    .background(Color.haCardBackground, in: RoundedRectangle(cornerRadius: 12))
                Text(labels.activity)
                    .font(.system(size: 14, weight: .medium))
            }
            if let entries = detail.activity {
                if entries.isEmpty || detail.activityFailed {
                    Text(detail.activityFailed ? labels.activityUnavailable : labels.noActivity)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                } else {
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                        ForEach(showsAllActivity ? entries : Array(entries.prefix(5))) { entry in
                            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                                if let avatar = entry.avatar {
                                    self.avatar(avatar, size: 48)
                                } else {
                                    Rectangle()
                                        .fill(Color.haDivider)
                                        .frame(width: 2, height: 48)
                                        .frame(width: 48)
                                }
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(entry.title)
                                        .font(.system(size: 14, weight: .medium))
                                    Text(entry.line)
                                        .font(.system(size: 12))
                                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                                }
                            }
                        }
                    }
                    if entries.count > 5, !showsAllActivity {
                        Divider()
                        Button(labels.showMore) {
                            showsAllActivity = true
                        }
                        .buttonStyle(.linkButton)
                    }
                }
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        }
        .padding(DesignSystem.Spaces.oneAndHalf)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.haNeutralQuietFill, in: RoundedRectangle(cornerRadius: 12))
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
