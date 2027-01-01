import HADashboardUIKit
import SwiftUI

/// The home dashboard's editor (`dialog-edit-home`) in a sheet: where the areas are rearranged,
/// then "Personalize" (the welcome message, the favourite entities dragged into their order, and
/// whether suggestions show beside them) and "Summaries" (the built-in summaries, each with the
/// switch that hides it, and the user's links, each with its editor and the button that removes
/// it, all dragged into their order). "Save" waits for a change and stores everything under `home`
/// for everyone, as the frontend does.
public struct DashboardEditHomeSheet<Host: DashboardHomeEditingHost>: View {
    @Environment(\.homeEditingStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var editor: HomeEditor?
    @State private var pages = NavigationPages(panels: nil)
    @State private var configurations: [String: HADashboardValue] = [:]
    @State private var targets: [HomeNavigationTarget] = []
    @State private var error: String?
    @State private var isSaving = false
    @State private var editedShortcut: HomeEditedShortcut?
    private let onOpenAreas: () -> Void
    private let onSaved: () -> Void

    /// - Parameters:
    ///   - onOpenAreas: The link to the areas' page was tapped; the sheet has closed itself.
    ///   - onSaved: The server took the change.
    public init(host: Host, onOpenAreas: @escaping () -> Void = {}, onSaved: @escaping () -> Void = {}) {
        self.host = host
        self.onOpenAreas = onOpenAreas
        self.onSaved = onSaved
    }

    public var body: some View {
        NavigationStack {
            Group {
                if let editor {
                    list(editor)
                } else if let error {
                    HAAlertView(error, alertType: .error)
                        .padding(DesignSystem.Spaces.two)
                        .frame(maxHeight: .infinity, alignment: .top)
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(strings.editorTitle)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(isSaving || editor?.isDirty == true)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(strings.cancel) {
                        dismiss()
                    }
                    .disabled(isSaving)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSaving {
                        ProgressView()
                    } else {
                        Button(strings.save) {
                            Task {
                                await save()
                            }
                        }
                        .disabled(editor?.isDirty != true)
                    }
                }
            }
        }
        .sheet(item: $editedShortcut) { edited in
            DashboardEditShortcutSheet(shortcut: edited.shortcut, targets: targets, page: page) { shortcut in
                editor?.replaceShortcut(at: edited.index, with: shortcut)
            }
            .environment(\.homeEditingStrings, strings)
            .environmentObject(host.context)
        }
        .task {
            await load()
        }
    }

    private func list(_ editor: HomeEditor) -> some View {
        HAInsetList {
            Section {
                HAAlertView(alertType: .info) {
                    Button {
                        dismiss()
                        onOpenAreas()
                    } label: {
                        Text(hint)
                            .multilineTextAlignment(.leading)
                    }
                    .buttonStyle(.plain)
                }
                .listRowInsets(EdgeInsets())
                .listRowBackground(Color.clear)
                if let error {
                    HAAlertView(error, alertType: .error)
                        .listRowInsets(EdgeInsets())
                        .listRowBackground(Color.clear)
                }
            } header: {
                Text(strings.editorDescription)
                    .textCase(nil)
            }
            Section {
                HASwitchField(
                    label: strings.welcomeMessage,
                    helper: strings.welcomeMessageHelper,
                    isOn: binding(\.showsWelcomeMessage, default: true)
                )
                ForEach(Array(editor.favoriteEntities.enumerated()), id: \.element) { index, entityId in
                    favoriteRow(entityId, index: index)
                }
                .onMove { source, destination in
                    self.editor?.moveFavorites(fromOffsets: source, toOffset: destination)
                }
                HAPickerField(
                    label: strings.addFavoriteEntity,
                    value: nil,
                    items: entityItems(excluding: editor.favoriteEntities),
                    placeholder: strings.addFavoriteEntity,
                    placeholderIcon: .plusIcon
                ) { entityId in
                    self.editor?.addFavorite(entityId ?? "")
                }
                HASwitchField(
                    label: strings.suggestedEntities,
                    helper: editor.favoritesAreFull
                        ? strings.suggestedEntitiesDisabledDescription
                        : strings.suggestedEntitiesDescription,
                    isOn: binding(\.showsSuggestedEntities, default: true),
                    isDisabled: editor.favoritesAreFull
                )
            } header: {
                header(strings.personalize, strings.personalizeDescription)
            }
            Section {
                ForEach(editor.rows, id: \.shortcut.id) { row in
                    shortcutRow(row.shortcut, index: row.index)
                }
                .onMove { source, destination in
                    self.editor?.moveShortcuts(fromOffsets: source, toOffset: destination)
                }
                HAPickerField(
                    label: strings.addCustomShortcut,
                    value: nil,
                    items: DashboardEditShortcutSheet.items(
                        targets.filter { !editor.customPaths.contains($0.path) },
                        strings: host.context.strings.navigation
                    ),
                    placeholder: strings.addCustomShortcut,
                    placeholderIcon: .plusIcon,
                    allowsCustomValue: true
                ) { path in
                    self.editor?.addShortcut(path: path ?? "")
                }
            } header: {
                header(strings.summaries, strings.summariesDescription)
            }
        }
        .environment(\.editMode, .constant(.active))
        .disabled(isSaving)
    }

    /// `editor.areas_hint`, the words of its link drawn as one.
    private var hint: AttributedString {
        var link = AttributedString(strings.areasPage)
        link.foregroundColor = Color.haPrimary
        link.underlineStyle = .single
        let marker = "\u{1}"
        let parts = strings.areasHint(marker).components(separatedBy: marker)
        var text = AttributedString(parts.first ?? "")
        if parts.count > 1 {
            text += link
            text += AttributedString(parts.dropFirst().joined(separator: strings.areasPage))
        }
        return text
    }

    private func header(_ title: String, _ description: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .haFont(.headline)
                .haTextStyle(.primary)
            Text(description)
                .haFont(.footnote)
        }
        .textCase(nil)
    }

    private func favoriteRow(_ entityId: String, index: Int) -> some View {
        let entity = host.context.states.snapshot.all.first { $0.entityId == entityId }
        let name = entity.map { host.context.presenter.name(entityId: entityId, entity: $0) } ?? entityId
        return HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            MaterialDesignIconsImage(
                icon: entity.map { host.context.presenter.icon(entityId: entityId, entity: $0) } ?? .shapeIcon,
                size: 24
            )
            .foregroundStyle(Color.haOnNeutralQuiet)
            // The row is called by its name, not by its icon.
            .accessibilityHidden(true)
            Text(name)
                .lineLimit(1)
            Spacer(minLength: DesignSystem.Spaces.one)
            iconButton(.deleteIcon, label: "\(strings.delete) \(name)") {
                editor?.removeFavorite(at: index)
            }
        }
    }

    @ViewBuilder
    private func shortcutRow(_ shortcut: HomeEditorShortcut, index: Int) -> some View {
        switch shortcut {
        case let .summary(key, isHidden):
            let name = strings.summaryName(key)
            Toggle(isOn: Binding(get: { !isHidden }, set: { editor?.setSummary(key, isShown: $0) })) {
                shortcutLabel(name, icon: key.icon, color: key.color)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .toggleStyle(.haSwitch)
        case let .custom(link):
            let page = page(link.path)
            let name = link.label ?? page.label
            HStack(spacing: DesignSystem.Spaces.one) {
                shortcutLabel(name, icon: link.icon ?? page.icon, color: link.color)
                Spacer(minLength: DesignSystem.Spaces.one)
                iconButton(.pencilIcon, label: "\(strings.edit) \(name)") {
                    editedShortcut = HomeEditedShortcut(index: index, shortcut: link)
                }
                iconButton(.deleteIcon, label: "\(strings.delete) \(name)") {
                    editor?.removeShortcut(at: index)
                }
            }
        }
    }

    private func shortcutLabel(_ name: String, icon: String, color: String?) -> some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            MaterialDesignIconsImage(
                icon: MaterialDesignIcons(serversideValueNamed: icon, fallback: .linkIcon),
                size: 24
            )
            .foregroundStyle(DashboardColor.color(named: color) ?? Color.haPrimary)
            .accessibilityHidden(true)
            Text(name)
                .lineLimit(1)
        }
    }

    private func iconButton(_ icon: MaterialDesignIcons, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(Color.haOnNeutralQuiet)
                .frame(width: 40, height: 40)
        }
        .buttonStyle(.haBorderless)
        .accessibilityLabel(label)
    }

    private func binding(_ keyPath: WritableKeyPath<HomeEditor, Bool>, default value: Bool) -> Binding<Bool> {
        Binding(get: { editor?[keyPath: keyPath] ?? value }, set: { editor?[keyPath: keyPath] = $0 })
    }

    /// The entities the picker offers, as the frontend's entity picker lists them: by name, with
    /// their id to find them by.
    private func entityItems(excluding favorites: [String]) -> [HAPickerItem] {
        let context = host.context
        return context.states.snapshot.all
            .filter { !favorites.contains($0.entityId) }
            .map { entity in
                HAPickerItem(
                    id: entity.entityId,
                    primary: context.presenter.name(entityId: entity.entityId, entity: entity),
                    secondary: entity.entityId,
                    icon: context.presenter.icon(entityId: entity.entityId, entity: entity)
                )
            }
            .sorted { $0.primary.localizedStandardCompare($1.primary) == .orderedAscending }
    }

    private func load() async {
        async let homeAnswer = host.homeEditing(.systemData(.home))
        async let panelsAnswer = host.homeEditing(.panels)
        let (home, panels) = await (homeAnswer, panelsAnswer)
        pages = NavigationPages(
            panels: try? panels.get(),
            areas: host.context.hass.areas,
            devices: host.context.hass.devices,
            strings: host.context.strings.navigation
        )
        targets = pages.targets()
        switch home {
        case let .success(home):
            editor = HomeEditor(config: home["value"])
        case let .failure(failure):
            error = failure.message ?? strings.failedToLoad
        }
        await loadViewsAndApps()
    }

    /// Reads the user's dashboards for their views, and the apps' pages where there are apps: the
    /// editor is already drawn, and what they hold joins the picker as it is known.
    private func loadViewsAndApps() async {
        let paths = pages.dashboardPaths
        configurations = await withTaskGroup(of: (String, HADashboardValue?).self) { group in
            for path in paths {
                group.addTask {
                    await (path, try? host.homeEditing(.dashboardConfiguration(urlPath: path)).get())
                }
            }
            return await group.reduce(into: [:]) { $0[$1.0] = $1.1 }
        }
        targets = pages.targets(configurations: configurations)
        guard host.context.hass.components.contains("hassio"),
              let apps = try? await host.homeEditing(.appPanels).get() else {
            return
        }
        targets = pages.targets(configurations: configurations, appPanels: apps["panels"])
    }

    /// What a link with no label or icon of its own borrows from the page it leads to.
    private func page(_ path: String) -> NavigationPageInfo {
        if let app = targets.first(where: { $0.group == .apps && $0.path == path }), let icon = app.icon {
            return NavigationPageInfo(label: app.label, icon: icon)
        }
        return pages.info(
            for: path,
            configuration: pages.dashboardPath(namingViewAt: path).flatMap { configurations[$0] }
        )
    }

    private func save() async {
        guard let editor else {
            return
        }
        isSaving = true
        defer { isSaving = false }
        switch await host.homeEditing(.saveSystemData(.home, editor.savedConfig)) {
        case .success:
            onSaved()
            dismiss()
        case .failure:
            // The frontend says this whatever the server said (`_saveConfig`).
            error = strings.saveFailed
        }
    }
}

#Preview {
    DashboardEditHomeSheet(host: DashboardPanelsPreviewHost())
}
