import HADashboardUI
import Shared
import SwiftUI

/// The map dashboard, drawn by the app: the map card of the frontend's map strategy in its panel
/// view, under a bar that is no more than a blur at its edge, with its overview (people, devices
/// and zones, by tab) in a sheet of the system's. Tapping one, on the map or in the list, selects
/// it: the map focuses on it and the sheet shows it with its activity. Anything else on the map
/// opens its details.
///
/// The sheet covers the tab bar, so it is up only when asked for (with the list button, or by
/// selecting something) where the tab bar is at the foot, and from the start where it is not.
struct NativeMapPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    /// Not observed: the places and the overview are worked out again when the states move, and
    /// kept, so that a state that moves without changing them redraws nothing.
    private let states: DashboardStateStore
    @State private var mapPlaces: [MapPlace] = []
    @State private var rows: [MapOverviewTab: [MapOverviewRow]] = [:]
    @State private var selectedID: String?
    @State private var tab = MapOverviewTab.people.rawValue
    @State private var detent = Self.peekDetent
    @State private var activity: [HAMapActivityEntry]?
    @State private var activityFailed = false
    /// What this page's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()
    /// What the sheet's own presentations grow out of when the pages have no namespace.
    @Namespace private var sheetNamespace
    @Environment(\.dashboardTransitionNamespace) private var transitionNamespace
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass

    private let title: String
    private let barItems: BarItems

    /// The domains the overview selects rather than opening their details.
    private static var selectableDomains: Set<Domain> {
        [.person, .deviceTracker, .zone]
    }

    /// The sheet's lowest height: its tabs and the first few rows.
    private static var peekFraction: CGFloat { 0.3 }

    private static var peekDetent: PresentationDetent {
        .fraction(peekFraction)
    }

    /// How much of the screen the sheet covers at a height, which the map's fits leave free. Read
    /// from the height it settles at rather than measured as it moves: a fit on every frame of a
    /// drag is what made dragging the sheet stutter.
    private func coveredFraction(at detent: PresentationDetent) -> CGFloat {
        detent == .medium ? 0.5 : Self.peekFraction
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

    private var isShowingOverview: Binding<Bool> {
        Binding(
            get: { viewModel.router.isShowingMapOverview },
            set: { viewModel.router.isShowingMapOverview = $0 }
        )
    }

    /// Where the tab bar is not at the foot of the screen, the sheet covers nothing and stays up.
    private var keepsOverviewUp: Bool {
        horizontalSizeClass == .regular
    }

    var body: some View {
        NavigationStack {
            GeometryReader { proxy in
                // In a scroll view that does not scroll: the bar softens what is under it only over
                // a scroll view, and is a hard-edged band over anything else.
                ScrollView {
                    map(insets: proxy.safeAreaInsets, height: proxy.size.height)
                        .frame(
                            width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                            height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
                        )
                }
                .scrollDisabled(true)
                .ignoresSafeArea()
            }
            .overlay(alignment: .bottomTrailing) {
                if #available(iOS 17.0, *), !viewModel.router.isShowingMapOverview, !tabs.isEmpty {
                    listButton
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .nativeHomeBarStyle()
            // The map goes on under the bar, with nothing of the bar over it but its buttons.
            .toolbarBackground(.hidden, for: .navigationBar)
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
        // Shown over the tabs, the map is not swiped away: a drag on it moves the map.
        .interactiveDismissDisabled()
        .sheet(isPresented: isShowingOverview, onDismiss: { selectedID = nil }) {
            overviewSheet
        }
        .onReceive(states.$revision) { _ in
            refresh()
        }
        .onAppear {
            if keepsOverviewUp {
                viewModel.router.isShowingMapOverview = true
            }
        }
        .onDisappear {
            viewModel.router.isShowingMapOverview = false
        }
        .task(id: selectedID) {
            await loadActivity()
        }
    }

    /// The map over the whole screen, with what it fits and its button kept clear of the bar at
    /// the top, and of the tab bar or the sheet at the foot.
    @ViewBuilder
    private func map(insets: EdgeInsets, height: CGFloat) -> some View {
        if #available(iOS 17.0, *) {
            let screenHeight = height + insets.top + insets.bottom
            let sheet = viewModel.router.isShowingMapOverview ? screenHeight * coveredFraction(at: detent) : 0
            HAMap(
                places: places,
                selectedID: selectedID,
                bottomInset: max(sheet, insets.bottom),
                showsControls: true,
                labels: HAMap.Labels(resetFocus: L10n.NativeHome.Map.resetFocus),
                onSelect: { place in select(place.id) },
                onDeselect: { deselect() }
            )
            .safeAreaPadding(.top, insets.top)
        } else {
            HAEmptyStateView(icon: .mapIcon, description: L10n.NativeHome.Unavailable.Page.message)
        }
    }

    /// Brings the overview back up once it has been put away.
    @available(iOS 17.0, *)
    private var listButton: some View {
        let button = Button {
            detent = Self.peekDetent
            viewModel.router.isShowingMapOverview = true
        } label: {
            Image(systemSymbol: .listBullet)
                .font(.title3)
                .frame(width: 32, height: 32)
        }
        .tint(.primary)
        .accessibilityLabel(L10n.NativeHome.Map.showList)
        return Group {
            if #available(iOS 26.0, *) {
                button
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
            } else {
                button
                    .buttonStyle(.bordered)
                    .buttonBorderShape(.circle)
            }
        }
        .padding(DesignSystem.Spaces.two)
    }

    /// The people, devices and zones, or the one selected, in the system's sheet: resting low over
    /// the map, which stays in reach under it, and pulled up for more.
    private var overviewSheet: some View {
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
        .padding(.top, DesignSystem.Spaces.two)
        // What is presented over the pages is presented from here while the sheet is up.
        .modifier(NativeHomePresentations(
            viewModel: viewModel,
            transitionNamespace: transitionNamespace ?? sheetNamespace,
            isOnTop: true
        ))
        .nativeHomeEnvironment(viewModel)
        // Resting low over the map, which stays in reach under it, and pulled up for more.
        // Half the screen at most: the map stays the page.
        .presentationDetents([Self.peekDetent, .medium], selection: $detent)
        .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        .presentationDragIndicator(.visible)
        // Where it stays up, nothing puts it away but leaving the page.
        .interactiveDismissDisabled(keepsOverviewUp)
        .modify { view in
            if #available(iOS 27.0, *), keepsOverviewUp {
                // At the side, as a map's card is on a large screen.
                view.presentationPlacement(.leading)
            } else {
                view
            }
        }
    }

    /// Works the places and the overview out again from the states, keeping them as they were
    /// when nothing in them changed.
    private func refresh() {
        let hiddenEntityIds = Set(context.hass.entities.values.filter(\.isHidden).map(\.entityId))
        let entities = states.all
        let places = MapRules.places(entities: entities, presenter: context.presenter, hiddenEntityIds: hiddenEntityIds)
            .sorted { $0.entityId < $1.entityId }
        if places != mapPlaces {
            mapPlaces = places
        }
        var newRows: [MapOverviewTab: [MapOverviewRow]] = [:]
        for tab in MapOverviewTab.allCases {
            newRows[tab] = MapOverview.rows(
                tab,
                entities: entities,
                presenter: context.presenter,
                hiddenEntityIds: hiddenEntityIds,
                userId: context.hass.user?.id
            )
        }
        if newRows != rows {
            rows = newRows
        }
    }

    // MARK: - The map

    /// What the map shows on this tab: people on People, devices on Devices, zones and anything
    /// else always, and the one selected whatever the tab (`_filterEntitiesForTab`).
    private var places: [HAMapPlace] {
        mapPlaces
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

    // MARK: - The overview

    private var tabs: [HAMapOverview.Tab] {
        MapOverviewTab.allCases.compactMap { tab in
            guard let rows = rows[tab], !rows.isEmpty else {
                return nil
            }
            return HAMapOverview.Tab(id: tab.rawValue, title: title(of: tab), items: rows.map(item))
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
        // Opened for it at half height; already up, it stays the height the user left it at.
        if !viewModel.router.isShowingMapOverview {
            detent = .medium
            viewModel.router.isShowingMapOverview = true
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
