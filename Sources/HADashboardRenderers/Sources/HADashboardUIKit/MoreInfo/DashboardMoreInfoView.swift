import HAKit
import SwiftUI

/// An entity's details, drawn natively: the controls of the entity's domain under a navigation
/// bar of the system's. The app's side of the frontend's more-info dialog, whose own header it
/// does not copy: a sheet of the app looks like the app's other sheets.
///
/// A domain with controls gets them; any other gets its row over its history and activity. The
/// buttons of the frontend's dialog header are in the bar, each opening a screen of the sheet:
/// the entity's history, its settings, what it is related to and everything the server says of
/// it. What has no native version yet (labels, voice assistants, joining media players) is asked
/// of whoever shows the dashboard by name, as a
/// ``DashboardUnavailableFeature``, to be said rather than swapped for something else.
public struct DashboardMoreInfoView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var path: [DashboardMoreInfoDestination] = []

    private let onClose: () -> Void

    public init(entity: DashboardEntityObservable, onClose: @escaping () -> Void) {
        self.entity = entity
        self.onClose = onClose
    }

    /// How tall the sheet of an entity's details can be: the screen, as the frontend's dialog is
    /// on a phone whatever it holds.
    public static func detents(forEntityId _: String) -> Set<PresentationDetent> {
        [.large]
    }

    /// Whether an entity's details can be shown natively, as it is now.
    public static func isNative(_ entity: HAEntity?) -> Bool {
        entity != nil
    }

    public var body: some View {
        NavigationStack(path: $path) {
            DashboardMoreInfoScreen(entity: entity)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton(alternativeAction: onClose)
                            .tint(.primary)
                    }
                }
                .navigationDestination(for: DashboardMoreInfoDestination.self) { destination in
                    Self.screen(for: destination, states: context.states)
                }
        }
        .haSoftTopEdge()
        .environment(\.dashboardMoreInfoPush) { path.append($0) }
        // On a screen behind one of the bar's buttons (history, settings, details…) a drag
        // is for the screen: it scrolls, or goes back. Only the details themselves are
        // pulled down to close.
        .interactiveDismissDisabled(!path.isEmpty)
        .haDialogSheet()
    }

    /// What a destination pushed onto the details shows.
    @ViewBuilder
    private static func screen(
        for destination: DashboardMoreInfoDestination,
        states: DashboardStateStore
    ) -> some View {
        let observable = states.observable(for: destination.entityId)
        switch destination.route {
        case nil where destination.address != nil:
            DashboardMoreInfoHostScreen(address: destination.address ?? "")
        case nil:
            DashboardMoreInfoScreen(entity: observable)
        case .history:
            if let state = observable.entity {
                DashboardMoreInfoHistoryScreen(entity: state)
            }
        case .settings:
            DashboardMoreInfoSettingsScreen(entityId: destination.entityId)
        case .related:
            DashboardMoreInfoRelatedScreen(entityId: destination.entityId)
        case .details:
            if let state = observable.entity {
                DashboardMoreInfoDetailsScreen(entity: state)
            }
        case .addTo:
            DashboardMoreInfoAddToScreen(entityId: destination.entityId)
        case .vacuumCleanAreas:
            DashboardMoreInfoVacuumCleanAreasScreen(entityId: destination.entityId)
        case .favorites:
            if let state = observable.entity {
                DashboardMoreInfoFavoritesScreen(entity: state)
            }
        case .copyFavorites:
            if let state = observable.entity {
                DashboardMoreInfoCopyFavoritesScreen(entity: state)
            }
        }
    }
}

#Preview {
    DashboardMoreInfoView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling"),
        onClose: {}
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
