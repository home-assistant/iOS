import HAKit
import SFSafeSymbols
import SwiftUI

/// The favourites an entity's details keep at hand, to edit: the colours of a light, the positions
/// (and the tilts) of a cover or a valve. The app's side of the edit mode of the frontend's
/// `ha-more-info-favorites`.
///
/// Each is dragged into its place, opened to be changed, or deleted once confirmed, and more are
/// added at the end. Every change is saved as it is made.
struct DashboardMoreInfoFavoritesScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var lists: [EntityFavoritesKind: [DashboardFavoriteItem]] = [:]
    /// The options of the entity's domain, as last saved.
    @State private var options: [String: HADashboardValue] = [:]
    @State private var isLoading = true
    /// Whether the entity's registry entry was read: without it there is nothing to change.
    @State private var hasEntry = false
    @State private var editedColor: DashboardFavoriteTarget?
    @State private var editedPosition: DashboardFavoriteTarget?
    @State private var positionText = ""
    @State private var deleted: DashboardFavoriteTarget?
    @State private var failure: String?
    /// The save under way, which the next one waits for.
    @State private var saving: Task<Void, Never>?

    let entity: HAEntity

    private var domain: Domain {
        Domain(entityId: entity.entityId) ?? .light
    }

    private static let swatchSize = CGSize(width: 48, height: 32)

    var body: some View {
        let kinds = EntityFavorites.kinds(of: entity)
        Group {
            if isLoading {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if !hasEntry {
                // An entity without a unique id has no entry in the registry to save them in.
                HAEmptyStateView(icon: .cogOffOutlineIcon, heading: context.strings.settingsUnavailable)
            } else {
                HAInsetList {
                    ForEach(kinds) { kind in
                        section(kind, isOnly: kinds.count == 1)
                    }
                }
                .environment(\.editMode, .constant(.active))
            }
        }
        .navigationTitle(
            domain == .light ? context.strings.favoritesEditColors : context.strings.moreInfoEditFavorites
        )
        .navigationBarTitleDisplayMode(.inline)
        .task(id: entity.entityId) {
            let start = ContinuousClock.now
            let entry = await context.loadEntitySettings(entity.entityId)
            await DashboardPushTransition.settle(since: start)
            if entry != nil {
                show(entry)
                hasEntry = true
            }
            isLoading = false
        }
        .sheet(item: $editedColor) { target in
            DashboardMoreInfoLightColorSheet(
                entity: context.states.observable(for: entity.entityId),
                title: title(for: target),
                initial: target.index.flatMap { color(at: $0) }
            ) { color in
                put(.object(color.serviceData), at: target)
            }
            .haSystemText()
            .environmentObject(context)
        }
        .alert(
            editedPosition.map(title(for:)) ?? "",
            isPresented: Binding(get: { editedPosition != nil }, set: { if !$0 { editedPosition = nil } }),
            presenting: editedPosition
        ) { target in
            TextField(
                positionLabel(target.kind),
                text: $positionText
            )
            .keyboardType(.numberPad)
            Button(context.strings.cancel, role: .cancel) {}
            Button(context.strings.favoriteSave) {
                // Nothing typed, or no number, leaves the favourites as they were.
                if let position = Double(positionText.trimmingCharacters(in: .whitespaces)) {
                    put(.number(position), at: target)
                }
            }
        } message: { target in
            Text(positionLabel(target.kind) + " (%)")
        }
        .alert(
            deleted.map { context.strings.favoriteDeleteTitle($0.kind) } ?? "",
            isPresented: Binding(get: { deleted != nil }, set: { if !$0 { deleted = nil } }),
            presenting: deleted
        ) { target in
            Button(context.strings.cancel, role: .cancel) {}
            Button(context.strings.settingsDelete, role: .destructive) {
                guard let index = target.index else { return }
                change(target.kind) { $0.remove(at: index) }
            }
        } message: { target in
            Text(context.strings.favoriteDeleteText(target.kind))
        }
        .alert(
            context.strings.settingsFailed,
            isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } }),
            presenting: failure
        ) { _ in
            Button(context.strings.ok, role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    // MARK: - The lists

    private func section(_ kind: EntityFavoritesKind, isOnly: Bool) -> some View {
        Section {
            ForEach(Array((lists[kind] ?? []).enumerated()), id: \.element.id) { index, item in
                row(item.value, target: DashboardFavoriteTarget(kind: kind, index: index), number: index + 1)
            }
            .onMove { source, destination in
                change(kind) { $0.move(fromOffsets: source, toOffset: destination) }
            }
            Button {
                edit(DashboardFavoriteTarget(kind: kind, index: nil))
            } label: {
                Label(context.strings.favoriteAdd(kind), systemSymbol: .plus)
            }
            .foregroundStyle(Color.haPrimary)
            .disabled(kind == .colors && isUnavailable)
        } header: {
            if !isOnly {
                Text(positionLabel(kind))
            }
        }
    }

    private func positionLabel(_ kind: EntityFavoritesKind) -> String {
        kind == .tiltPositions ? context.strings.coverTiltPosition : context.strings.coverPosition
    }

    private var isUnavailable: Bool {
        entity.state == Domain.State.unavailable.rawValue
    }

    private func row(_ value: HADashboardValue, target: DashboardFavoriteTarget, number: Int) -> some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            Button {
                edit(target)
            } label: {
                HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                    if let color = LightFavoriteColor(value: value, kelvinRange: LightColorRules.kelvinRange(entity)) {
                        Capsule()
                            .fill(color.color)
                            .overlay {
                                Capsule().strokeBorder(Color(uiColor: .separator), lineWidth: color.isPale ? 1 : 0)
                            }
                            .frame(width: Self.swatchSize.width, height: Self.swatchSize.height)
                        Text(color.text)
                    } else {
                        Text(FavoritePositionsFeature.text(value.doubleValue ?? .zero))
                    }
                    Spacer(minLength: DesignSystem.Spaces.one)
                    MaterialDesignIconsImage(icon: .pencilIcon, size: 24)
                        .foregroundStyle(Color.haOnNeutralQuiet)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(target.kind == .colors && isUnavailable)
            .accessibilityLabel(label(value, kind: target.kind, number: number))
            Button {
                deleted = target
            } label: {
                MaterialDesignIconsImage(icon: .deleteIcon, size: 24)
                    .foregroundStyle(Color.haOnNeutralQuiet)
                    .frame(width: 40, height: 40)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(context.strings.favoriteDelete(target.kind, number))
        }
    }

    private func label(_ value: HADashboardValue, kind: EntityFavoritesKind, number: Int) -> String {
        let text = FavoritePositionsFeature.text(value.doubleValue ?? .zero)
        return switch kind {
        case .colors: context.strings.favoriteEditColor(number)
        case .positions: context.strings.coverSetPosition(text)
        case .tiltPositions: context.strings.coverSetTiltPosition(text)
        }
    }

    private func title(for target: DashboardFavoriteTarget) -> String {
        target.index == nil
            ? context.strings.favoriteAddTitle(target.kind)
            : context.strings.favoriteEditTitle(target.kind)
    }

    private func color(at index: Int) -> LightFavoriteColor? {
        guard let colors = lists[.colors], colors.indices.contains(index) else {
            return nil
        }
        return LightFavoriteColor(value: colors[index].value, kelvinRange: LightColorRules.kelvinRange(entity))
    }

    // MARK: - Changing them

    private func edit(_ target: DashboardFavoriteTarget) {
        guard target.kind != .colors else {
            // The light shows the colour that is being changed.
            if let color = target.index.flatMap({ color(at: $0) }) {
                context.callService(
                    domain: .light,
                    service: .turnOn,
                    entityId: entity.entityId,
                    data: color.serviceData
                )
            }
            editedColor = target
            return
        }
        positionText = target.index.flatMap { index in
            lists[target.kind].map { FavoritePositionsFeature.id($0[index].value.doubleValue ?? .zero) }
        } ?? ""
        editedPosition = target
    }

    /// Puts a favourite where the one being edited was, or at the end.
    private func put(_ value: HADashboardValue, at target: DashboardFavoriteTarget) {
        change(target.kind) { items in
            if let index = target.index, items.indices.contains(index) {
                items[index] = DashboardFavoriteItem(value: value)
            } else {
                items.append(DashboardFavoriteItem(value: value))
            }
        }
    }

    /// Changes a list and saves it, after whatever is still being saved.
    private func change(_ kind: EntityFavoritesKind, _ change: (inout [DashboardFavoriteItem]) -> Void) {
        var items = lists[kind] ?? []
        change(&items)
        let values = items.map(\.value)
        let kept = EntityFavorites.normalized(values, kind: kind)
        lists[kind] = kept == values ? items : kept.map(DashboardFavoriteItem.init(value:))
        options = EntityFavorites.options(saving: kept, as: kind, in: options)
        context.feedback(.tap)
        let changes = EntityFavorites.changes(options: options, domain: domain)
        let previous = saving
        saving = Task {
            await previous?.value
            if let error = await context.saveEntitySettings(entity.entityId, changes) {
                failure = error
                // What the server still has.
                if let entry = await context.loadEntitySettings(entity.entityId) {
                    show(entry)
                }
            }
        }
    }

    private func show(_ entry: HADashboardValue?) {
        options = EntityFavorites.options(entry: entry, domain: domain)
        lists = DashboardEntityFavorites.all(entry: entry, entity: entity)
            .mapValues { $0.map(DashboardFavoriteItem.init(value:)) }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("cover.blinds") {
        NavigationStack {
            DashboardMoreInfoFavoritesScreen(entity: entity)
        }
        .environmentObject(DashboardPreviewFixtures.context)
    }
}
