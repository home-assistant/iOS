import HADashboardUIKit
import SwiftUI

/// The editor of a link of the home overview's row of shortcuts (`dialog-edit-shortcut`), in a
/// sheet: where it leads, its label, its icon and its colour. A label or an icon left empty is the
/// page's own, which the fields show. "Save" waits for a change and hands the link back
/// to the list it came from; nothing is sent to the server from here.
public struct DashboardEditShortcutSheet: View {
    @Environment(\.homeEditingStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var context: DashboardContext
    @State private var shortcut: HomeCustomShortcut
    private let initial: HomeCustomShortcut
    private let targets: [HomeNavigationTarget]
    private let page: (_ path: String) -> NavigationPageInfo
    private let onSave: (HomeCustomShortcut) -> Void

    /// - Parameters:
    ///   - targets: The pages a link can lead to; any other address can be typed.
    ///   - page: What the page at an address is called and drawn with.
    ///   - onSave: Called with the link as it is saved.
    public init(
        shortcut: HomeCustomShortcut,
        targets: [HomeNavigationTarget],
        page: @escaping (_ path: String) -> NavigationPageInfo,
        onSave: @escaping (HomeCustomShortcut) -> Void
    ) {
        _shortcut = State(initialValue: shortcut)
        self.initial = shortcut
        self.targets = targets
        self.page = page
        self.onSave = onSave
    }

    public var body: some View {
        let page = page(shortcut.path)
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                    HAPickerField(
                        label: strings.shortcutPath,
                        value: shortcut.path,
                        items: Self.items(targets, strings: context.strings.navigation),
                        placeholderIcon: .linkIcon,
                        allowsCustomValue: true,
                        isRequired: true
                    ) { shortcut.path = $0 ?? "" }
                    HAInput(
                        label: strings.shortcutLabel,
                        text: Binding(get: { shortcut.label ?? "" }, set: { shortcut.label = $0.isEmpty ? nil : $0 }),
                        placeholder: page.label,
                        keepsCase: true
                    )
                    HAIconPicker(
                        label: strings.shortcutIcon,
                        value: shortcut.icon,
                        fallbackIcon: MaterialDesignIcons(
                            serversideValueNamed: page.icon,
                            fallback: .linkIcon
                        )
                    ) { shortcut.icon = $0 }
                    HAPickerField(
                        label: strings.shortcutColor,
                        value: shortcut.color,
                        items: RegistriesThemeColor.palette.map {
                            HAPickerItem(id: $0.rawValue, primary: strings.colorName($0))
                        },
                        allowsCustomValue: true
                    ) { shortcut.color = $0 }
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle(strings.editShortcut)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(shortcut != initial)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(strings.cancel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.save) {
                        onSave(shortcut)
                        dismiss()
                    }
                    .disabled(shortcut == initial || shortcut.path.isEmpty)
                }
            }
        }
        .haSoftTopEdge()
    }

    /// The pages as the picker lists them: by what they are called, with their address under, below
    /// the heading of their kind.
    static func items(_ targets: [HomeNavigationTarget], strings: NavigationPageStrings) -> [HAPickerItem] {
        targets.map { target in
            HAPickerItem(
                id: target.path,
                primary: target.label,
                secondary: target.path,
                icon: target.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: .linkIcon) },
                section: strings.groupTitles[target.group]
            )
        }
    }
}

#Preview {
    DashboardEditShortcutSheet(
        shortcut: HomeCustomShortcut(path: "/map", label: "Where is everyone", color: "teal"),
        targets: [HomeNavigationTarget(path: "/map", label: "Map", icon: "mdi:map")],
        page: { _ in NavigationPageInfo(label: "Map", icon: "mdi:map") },
        onSave: { _ in }
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
