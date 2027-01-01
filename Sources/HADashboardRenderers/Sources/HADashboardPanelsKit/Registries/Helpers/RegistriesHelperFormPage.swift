import HADashboardUIKit
import SwiftUI

/// The form of a helper the frontend draws itself (toggle, button, date and time, number,
/// dropdown, text, counter, timer, schedule).
///
/// With no entity it creates a helper of the domain, as `dialog-helper-detail` does once a type is
/// picked. With one it edits the helper behind the entity, as `entity-settings-helper-tab` does:
/// the domain's helpers are read (`<domain>/list`) and the one whose id is the entity's unique id
/// is shown, with a button that deletes it after asking. An entity with no such helper was set up
/// in YAML, which the page says.
///
/// It is shown in a navigation stack of its own, in a sheet, and leaves once the server took the
/// change; `onDone` is told.
public struct RegistriesHelperFormPage<Host: DashboardRegistriesHost>: View {
    /// What the page of an entity's helper shows.
    private enum Phase {
        case loading
        case failed
        /// The helper's integration is not set up on the server.
        case notLoaded
        /// The entity has no helper made in the interface.
        case notEditable
        case editing(item: [String: HADashboardValue], name: String?)
    }

    @Environment(\.registriesStrings) private var strings
    @Environment(\.registriesIsPushed) private var isPushed
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var phase = Phase.loading
    private let domain: HelperDomain
    private let entityId: String?
    private let onDone: () -> Void

    /// - Parameters:
    ///   - entityId: The entity whose helper is edited, `nil` to create a helper.
    ///   - onDone: Called once the server created, updated or deleted the helper.
    public init(host: Host, domain: HelperDomain, entityId: String? = nil, onDone: @escaping () -> Void = {}) {
        self.host = host
        self.domain = domain
        self.entityId = entityId
        self.onDone = onDone
    }

    public var body: some View {
        if let entityId {
            existing
                .task {
                    await load(entityId)
                }
        } else {
            RegistriesHelperEditor(host: host, domain: domain, onDone: onDone)
        }
    }

    @ViewBuilder private var existing: some View {
        let words = strings.helpers
        switch phase {
        case .loading:
            note {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        case .failed:
            note {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.loadFailed) {}
            }
        case .notLoaded:
            note {
                message(HAAlertView(words.platformNotLoaded(domain.rawValue), alertType: .warning))
            }
        case .notEditable:
            note {
                message(HAAlertView(words.yamlNotEditable, alertType: .info))
            }
        case let .editing(item, name):
            RegistriesHelperEditor(host: host, domain: domain, item: item, name: name, onDone: onDone)
        }
    }

    /// What the page says in place of a form, under the helper's kind and with a way out.
    private func note(@ViewBuilder _ content: () -> some View) -> some View {
        content()
            .navigationTitle(strings.helpers.typeName(domain))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !isPushed {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton()
                    }
                }
            }
    }

    private func message(_ alert: some View) -> some View {
        ScrollView {
            alert
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// `_getItem`: the helper of the domain whose id is the entity's unique id.
    private func load(_ entityId: String) async {
        let components = host.context.hass.components
        guard components.isEmpty || components.contains(domain.rawValue) else {
            phase = .notLoaded
            return
        }
        guard case let .success(entities) = await host.config(.entities),
              case let .success(helpers) = await host.registries(.helpers(domain)) else {
            phase = .failed
            return
        }
        let entry = ConfigEntity.list(from: entities).first { $0.entityId == entityId }
        let item = entry?.uniqueId.flatMap { uniqueId in
            helpers.arrayValue?.first { $0["id"]?.stringValue == uniqueId }?.objectValue
        }
        guard let item else {
            phase = .notEditable
            return
        }
        phase = .editing(item: item, name: entry?.name ?? entry?.originalName)
    }
}

#Preview("Create") {
    NavigationStack {
        RegistriesHelperFormPage(host: DashboardRegistriesPreviewHost(), domain: .counter)
    }
}

#Preview("Edit") {
    NavigationStack {
        RegistriesHelperFormPage(
            host: DashboardRegistriesPreviewHost(context: RegistriesPreviewFixtures.helpersContext),
            domain: .inputNumber,
            entityId: "input_number.target_temperature"
        )
    }
}
