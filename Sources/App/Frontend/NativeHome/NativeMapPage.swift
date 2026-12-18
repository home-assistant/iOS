import HADashboardUI
import Shared
import SwiftUI

/// The map dashboard, drawn by the app: the map card of the frontend's map strategy in its panel
/// view, with its overview drawer. People, devices and zones are listed by tab; tapping one, on
/// the map or in the list, selects it: the map focuses on it and the drawer shows it with its
/// activity. Anything else on the map opens its details.
struct NativeMapPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @ObservedObject private var states: DashboardStateStore
    @State private var selectedID: String?
    @State private var tab = MapOverviewTab.people.rawValue
    @State private var drawer = HABottomDrawerPosition.half
    @State private var activity: [HAMapActivityEntry]?
    @State private var activityFailed = false
    /// What this page's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    private let title: String
    private let barItems: BarItems

    /// The domains the drawer selects rather than opening their details.
    private static var selectableDomains: Set<Domain> {
        [.person, .deviceTracker, .zone]
    }

    init(viewModel: NativeHomeViewModel, title: String, @ToolbarContentBuilder barItems: () -> BarItems) {
        self.viewModel = viewModel
        self.states = viewModel.context.states
        self.title = title
        self.barItems = barItems()
    }

    private var context: DashboardContext {
        viewModel.context
    }

    private var hiddenEntityIds: Set<String> {
        Set(context.hass.entities.values.filter(\.isHidden).map(\.entityId))
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                ZStack(alignment: .bottom) {
                    if #available(iOS 17.0, *) {
                        HAMap(
                            places: places,
                            selectedID: selectedID,
                            bottomInset: HABottomDrawer<EmptyView>.coveredHeight(at: drawer, in: proxy.size.height),
                            showsControls: true,
                            labels: HAMap.Labels(
                                zoomIn: L10n.NativeHome.Map.zoomIn,
                                zoomOut: L10n.NativeHome.Map.zoomOut,
                                resetFocus: L10n.NativeHome.Map.resetFocus
                            ),
                            onSelect: { place in select(place.id) },
                            onDeselect: { deselect() }
                        )
                        .ignoresSafeArea(edges: .bottom)
                    } else {
                        HAEmptyStateView(icon: .mapIcon, description: L10n.NativeHome.Unavailable.Page.message)
                    }
                    if !tabs.isEmpty {
                        HABottomDrawer(position: $drawer) {
                            HAMapOverview(
                                tabs: tabs,
                                selectedTab: $tab,
                                detail: detail,
                                labels: HAMapOverview.Labels(
                                    back: L10n.NativeHome.Map.back,
                                    directions: L10n.NativeHome.Map.directions,
                                    settings: L10n.NativeHome.Map.settings,
                                    activity: L10n.NativeHome.Map.activity,
                                    noActivity: L10n.NativeHome.Map.noActivity,
                                    activityUnavailable: L10n.NativeHome.Map.activityUnavailable,
                                    showMore: L10n.NativeHome.Map.showMore
                                ),
                                onSelect: { item in select(item.id) },
                                onBack: { deselect() },
                                onDirections: openDirections,
                                onSettings: { selectedID.map { context.run(.moreInfo(entityId: $0)) } }
                            )
                        }
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .nativeHomeBarStyle()
            .toolbar {
                barItems
                NativeHomeMenuItem(
                    viewModel: viewModel,
                    editTitle: nil,
                    onEdit: {},
                    notificationsSourceID: notificationsSourceID
                )
            }
        }
        .task(id: selectedID) {
            await loadActivity()
        }
    }

    // MARK: - The map

    /// What the map shows on this tab: people on People, devices on Devices, zones and anything
    /// else always, and the one selected whatever the tab (`_filterEntitiesForTab`).
    private var places: [HAMapPlace] {
        MapRules.places(entities: states.all, presenter: context.presenter, hiddenEntityIds: hiddenEntityIds)
            .filter { place in
                if place.entityId == selectedID {
                    return true
                }
                switch Domain(entityId: place.entityId) {
                case .person: return tab == MapOverviewTab.people.rawValue
                case .deviceTracker: return tab == MapOverviewTab.devices.rawValue
                default: return true
                }
            }
            .map { place in
                HAMapPlace(
                    id: place.entityId,
                    name: place.name,
                    label: place.label,
                    latitude: place.latitude,
                    longitude: place.longitude,
                    radius: place.radius,
                    isZone: place.kind == .zone,
                    isPassive: place.isPassive,
                    color: color(place.color),
                    icon: place.icon
                        .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .mapMarkerRadiusIcon) },
                    // Radii on the Zones tab, and the selected zone's.
                    showsRadius: tab == MapOverviewTab.zones.rawValue
                )
            }
    }

    private func color(_ color: MapPlace.Color) -> Color {
        switch color {
        case .primary: Color.haPrimary
        case .secondaryText: Color(uiColor: .secondaryLabel)
        case let .palette(index): FrontendColors(rawValue: "--color-\(index)")?.color ?? .haPrimary
        }
    }

    // MARK: - The drawer

    private var tabs: [HAMapOverview.Tab] {
        MapOverviewTab.allCases.compactMap { tab in
            let rows = MapOverview.rows(
                tab,
                entities: states.all,
                presenter: context.presenter,
                hiddenEntityIds: hiddenEntityIds,
                userId: context.hass.user?.id
            )
            return rows.isEmpty ? nil : HAMapOverview.Tab(
                id: tab.rawValue,
                title: title(of: tab),
                items: rows.map(item)
            )
        }
    }

    private func title(of tab: MapOverviewTab) -> String {
        switch tab {
        case .people: L10n.NativeHome.Map.people
        case .devices: L10n.NativeHome.Map.devices
        case .zones: L10n.NativeHome.Map.zones
        }
    }

    private func item(_ row: MapOverviewRow) -> HAMapOverviewItem {
        let isZone = Domain(entityId: row.entityId) == .zone
        let supporting: String
        if let count = row.peopleCount {
            supporting = switch count {
            case 0: L10n.NativeHome.Map.noOneHere
            case 1: L10n.NativeHome.Map.onePerson
            default: L10n.NativeHome.Map.peopleCount(count)
            }
        } else {
            supporting = [row.stateText, Self.relative(row.lastUpdated, locale: context.presenter.language)]
                .joined(separator: DashboardEntityPresenter.separator)
        }
        let avatar: HAMapOverviewItem.Avatar = if isZone, let zoneColor = row.color {
            .zone(
                row.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .mapMarkerRadiusIcon) }
                    ?? .mapMarkerRadiusIcon,
                color(zoneColor)
            )
        } else if Domain(entityId: row.entityId) == .person {
            .initials(row.initials)
        } else {
            .icon(context.presenter.icon(entityId: row.entityId, entity: states.entity(row.entityId)))
        }
        return HAMapOverviewItem(
            id: row.entityId,
            name: row.isMe ? L10n.NativeHome.Map.me : row.name,
            supporting: supporting,
            avatar: avatar,
            isDimmed: !row.isLocated
        )
    }

    private var detail: HAMapOverview.Detail? {
        guard let selectedID else {
            return nil
        }
        let item = tabs.flatMap(\.items).first { $0.id == selectedID }
            ?? HAMapOverviewItem(
                id: selectedID,
                name: context.entityName(selectedID),
                supporting: "",
                avatar: .icon(.mapMarkerIcon)
            )
        return HAMapOverview.Detail(
            item: item,
            canGetDirections: location(of: selectedID) != nil,
            canOpenSettings: context.hass.user?.isAdmin == true,
            activity: activity,
            activityFailed: activityFailed
        )
    }

    private static func relative(_ date: Date, locale: Locale) -> String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        formatter.locale = locale
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    // MARK: - Selecting

    private func select(_ entityId: String) {
        guard let domain = Domain(entityId: entityId), Self.selectableDomains.contains(domain) else {
            context.run(.moreInfo(entityId: entityId))
            return
        }
        activity = nil
        selectedID = entityId
        if drawer == .collapsed {
            withAnimation(.spring(duration: 0.3)) {
                drawer = .half
            }
        }
    }

    private func deselect() {
        selectedID = nil
    }

    private func location(of entityId: String) -> (latitude: Double, longitude: Double)? {
        MapRules.places(entities: states.all, presenter: context.presenter, includesPassiveZones: true)
            .first { $0.entityId == entityId }
            .map { ($0.latitude, $0.longitude) }
    }

    /// Directions in Apple Maps, as the frontend's `navigation-url` opens on iOS.
    private func openDirections() {
        guard let selectedID, let location = location(of: selectedID),
              let url = URL(string: "https://maps.apple.com/?daddr=\(location.latitude),\(location.longitude)") else {
            return
        }
        UIApplication.shared.open(url)
    }

    /// `map-activity`: what a person or device went through over the last day, newest first,
    /// up to twenty, leaving out what is not a state and the state it opened the day in.
    private func loadActivity() async {
        guard let selectedID, Domain(entityId: selectedID) != .zone,
              let entity = states.entity(selectedID) else {
            activity = selectedID == nil ? nil : []
            return
        }
        let points = await context.loadStateHistory(selectedID, 24)
        let presenter = context.presenter
        let zones = states.all.filter { Domain(entityId: $0.entityId) == .zone }
        activity = points.dropFirst().reversed()
            .filter { $0.state != Domain.State.unavailable.rawValue && $0.state != Domain.State.unknown.rawValue }
            .prefix(20)
            .enumerated()
            .map { index, point in
                let zone = point.state == "home" ? zones.first { $0.entityId == MapRules.homeZone }
                    : zones.first { presenter.name(entityId: $0.entityId, entity: $0) == point.state }
                return HAMapActivityEntry(
                    id: "\(index)",
                    title: presenter.stateName(point.state, of: entity),
                    line: [presenter.timeText(point.date), Self.relative(point.date, locale: presenter.language)]
                        .joined(separator: DashboardEntityPresenter.separator),
                    avatar: zone.map { zone in
                        .zone(
                            (zone.attributes.dictionary["icon"] as? String)
                                .map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .mapMarkerRadiusIcon) }
                                ?? .mapMarkerRadiusIcon,
                            color(MapRules.zoneColor(zone.entityId, isPassive: false))
                        )
                    }
                )
            }
    }
}

#Preview {
    NativeMapPage(viewModel: NativeHomeViewModel(server: ServerFixture.standard), title: "Map") {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    }
}
