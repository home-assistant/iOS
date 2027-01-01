import HADashboardUIKit
import SwiftUI

/// The tags page of Home Assistant's settings (`ha-config-tags`) with its tag dialog
/// (`dialog-tag-detail`): each tag with when it was last scanned; a tag opens its editor, with
/// the QR code that stands for it, the bar's plus makes a new one, and the editor deletes after
/// asking. Writing a tag to an NFC sticker is the app's own.
public struct RegistriesTagsPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var editing: RegistriesEditorTarget<ConfigTag>?
    @State private var reloadToken = 0

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        RegistriesListPage(
            title: strings.tagsTitle,
            reloadToken: reloadToken,
            load: { await host.config(.tags, ConfigTag.list(from:)) },
            content: { tags in
                Section {
                    if tags.isEmpty {
                        DashboardConfigEmptyRow(text: strings.tagsNone)
                    }
                    ForEach(tags) { tag in
                        RegistriesRowButton(
                            title: tag.displayName,
                            lines: [lastScanned(tag)],
                            action: { editing = .existing(id: tag.id, tag) },
                            icon: { DashboardConfigIcon(icon: .nfcVariantIcon) }
                        )
                    }
                }
            }
        )
        .toolbar {
            RegistriesAddButton(title: strings.tagAdd) { editing = .new }
        }
        .registriesSheet(host: host, item: $editing) { target in
            RegistriesTagEditorPage(host: host, tag: target.item, onDone: { reloadToken += 1 })
        }
    }

    private func lastScanned(_ tag: ConfigTag) -> String {
        guard let date = tag.lastScanned else {
            return strings.tagNeverScanned
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = host.context.presenter.language
        return panelStrings.config.tagsLastScanned(formatter.localizedString(for: date, relativeTo: Date()))
    }
}

#Preview {
    NavigationStack {
        RegistriesTagsPage(host: DashboardRegistriesPreviewHost())
    }
}
