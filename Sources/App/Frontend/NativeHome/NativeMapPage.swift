import HADashboardUI
import Shared
import SwiftUI

/// The map of where people and things are, drawn by the app: each zone, and each entity that says
/// where it is and is not at home. The app's side of the frontend's map panel. A marker opens its
/// entity's details.
struct NativeMapPage<BarItems: ToolbarContent>: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @ObservedObject private var states: DashboardStateStore
    /// What this page's bell is called as a transition source.
    @State private var notificationsSourceID = NativeHomeMenuItem.newNotificationsSourceID()

    private let title: String
    private let barItems: BarItems

    /// The frontend's chart colours, which zones and markers take one after the other.
    private static var palette: [FrontendColors] {
        [.color1, .color2, .color3, .color4, .color5, .color6, .color7, .color8, .color9, .color10]
    }

    private static var homeZone: String { "zone.home" }

    init(viewModel: NativeHomeViewModel, title: String, @ToolbarContentBuilder barItems: () -> BarItems) {
        self.viewModel = viewModel
        self.states = viewModel.context.states
        self.title = title
        self.barItems = barItems()
    }

    var body: some View {
        NavigationStack {
            Group {
                if #available(iOS 17.0, *) {
                    HAMap(places: places) { place in
                        viewModel.router.presentMoreInfo(entityId: place.id)
                    }
                    .ignoresSafeArea(edges: .bottom)
                } else {
                    HAEmptyStateView(icon: .mapIcon, description: L10n.NativeHome.Unavailable.Page.message)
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
    }

    /// The places, coloured as the frontend colours them: the home zone in the primary colour, a
    /// passive zone in the secondary text colour, and the others one palette colour after the
    /// other.
    private var places: [HAMapPlace] {
        var zoneIndex = 0
        var entityIndex = 0
        return MapRules.places(entities: states.all, presenter: viewModel.context.presenter).map { place in
            let color: Color
            if place.entityId == Self.homeZone {
                color = FrontendColors.primaryColor.color
            } else if place.isPassive {
                color = FrontendColors.secondaryTextColor.color
            } else if place.kind == .zone {
                color = Self.palette[zoneIndex % Self.palette.count].color
                zoneIndex += 1
            } else {
                color = Self.palette[entityIndex % Self.palette.count].color
                entityIndex += 1
            }
            return HAMapPlace(
                id: place.entityId,
                name: place.name,
                label: place.label,
                latitude: place.latitude,
                longitude: place.longitude,
                radius: place.radius,
                isZone: place.kind == .zone,
                isPassive: place.isPassive,
                color: color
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
