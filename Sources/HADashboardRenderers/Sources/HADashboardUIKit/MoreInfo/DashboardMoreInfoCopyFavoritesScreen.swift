import HAKit
import SwiftUI

/// Gives an entity's favourites to others: the ones of its kind that can do what the favourites
/// ask for, picked and sent the lists together. The app's side of the form behind the frontend's
/// "Copy favorites to...".
struct DashboardMoreInfoCopyFavoritesScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss
    @State private var favorites: [EntityFavoritesKind: [HADashboardValue]]?
    @State private var selection: HADashboardValue?
    @State private var isLoading = true
    @State private var isSaving = false
    @State private var failures: [String] = []

    let entity: HAEntity

    private var domain: Domain {
        Domain(entityId: entity.entityId) ?? .light
    }

    private var selected: [String] {
        selection?.arrayValue?.compactMap(\.stringValue) ?? []
    }

    var body: some View {
        Group {
            if let favorites {
                HAInsetList {
                    DashboardSelectorView(
                        selector: .entity(HADashboardEntitySelector(
                            isMultiple: true,
                            includeEntities: Self.candidates(for: favorites, of: entity, context: context)
                        )),
                        value: $selection,
                        label: context.strings.favoritesCopyEntities,
                        helper: context.strings.favoritesCopyHelper(domain),
                        isRequired: true
                    )
                }
                .disabled(isSaving)
            } else if !isLoading {
                HAEmptyStateView(icon: .cogOffOutlineIcon, heading: context.strings.settingsUnavailable)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(context.strings.moreInfoCopyFavorites)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                if isSaving {
                    ProgressView()
                } else {
                    Button(context.strings.favoritesCopy) {
                        copy()
                    }
                    .disabled(selected.isEmpty)
                }
            }
        }
        .task(id: entity.entityId) {
            let start = ContinuousClock.now
            let entry = await context.loadEntitySettings(entity.entityId)
            await DashboardPushTransition.settle(since: start)
            favorites = entry.map { DashboardEntityFavorites.all(entry: $0, entity: entity) }
            isLoading = false
        }
        .alert(
            context.strings.favoritesCopyFailed(failures.count),
            isPresented: Binding(get: { !failures.isEmpty }, set: { if !$0 { failures = [] } })
        ) {
            Button(context.strings.ok, role: .cancel) {
                dismiss()
            }
        } message: {
            Text(failures.joined(separator: "\n"))
        }
    }

    /// The entities that can be given the favourites: ones the registry knows, which can keep them.
    static func candidates(
        for favorites: [EntityFavoritesKind: [HADashboardValue]],
        of entity: HAEntity,
        context: DashboardContext
    ) -> [String] {
        let entityIds = context.states.snapshot.all
            .filter { EntityFavorites.canCopy(favorites, from: entity, to: $0) }
            .map(\.entityId)
            .filter { context.hass.entities[$0] != nil }
            .sorted()
        // A selector told to offer no entity in particular offers all of them.
        return entityIds.isEmpty ? [""] : entityIds
    }

    private func copy() {
        guard let favorites else {
            return
        }
        let options = favorites.reduce(into: [String: HADashboardValue]()) { $0[$1.key.rawValue] = .array($1.value) }
        let changes = EntityFavorites.changes(options: options, domain: domain)
        let entityIds = selected
        isSaving = true
        context.feedback(.tap)
        Task {
            var errors: [String] = []
            for entityId in entityIds {
                if let error = await context.saveEntitySettings(entityId, changes) {
                    errors.append(error)
                }
            }
            isSaving = false
            failures = errors
            if errors.isEmpty {
                dismiss()
            }
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("cover.blinds") {
        NavigationStack {
            DashboardMoreInfoCopyFavoritesScreen(entity: entity)
        }
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
