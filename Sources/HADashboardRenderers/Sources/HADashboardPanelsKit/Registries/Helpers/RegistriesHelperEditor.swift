import HADashboardUIKit
import SwiftUI

/// The form of one helper, as `dialog-helper-detail` shows it for a new one ("Create Toggle",
/// "Create") and `entity-settings-helper-tab` for one that exists ("Update", "Delete"): the
/// domain's fields, a dropdown's options and a schedule's week under them, and what is sent.
///
/// A new helper with an area is created, then its entity is looked up and given the area, as the
/// dialog does. When that last part fails the form stays with what went wrong, and sending it
/// again only tries the area again: the helper exists by then.
struct RegistriesHelperEditor<Host: DashboardRegistriesHost>: View {
    /// The name of the field that holds whether a new schedule has a time block. The form's page
    /// only knows required fields, so the week's editor fills this one for "Create" to wait for a
    /// block, as the dialog's does.
    static var hasBlocksField: String { "has_blocks" }

    @Environment(\.registriesStrings) private var strings
    @ObservedObject private var host: Host
    @State private var createdId: String?
    private let domain: HelperDomain
    private let item: [String: HADashboardValue]?
    private let name: String?
    private let onDone: () -> Void

    /// - Parameters:
    ///   - item: The helper as the server lists it. `nil` for a new one; one without an id starts
    ///     a new helper from another's values.
    ///   - name: What the helper's entity is called, for the question asked before deleting it.
    init(
        host: Host,
        domain: HelperDomain,
        item: [String: HADashboardValue]? = nil,
        name: String? = nil,
        onDone: @escaping () -> Void = {}
    ) {
        self.host = host
        self.domain = domain
        self.item = item
        self.name = name
        self.onDone = onDone
    }

    var body: some View {
        let words = strings.helpers
        RegistriesFormPage(
            host: host,
            title: isNew ? words.createPlatform(words.typeName(domain)) : helperName,
            fields: fields,
            data: initialData,
            labels: RegistriesHelperForm.labels(for: domain, strings: words),
            helpers: RegistriesHelperForm.helpers(for: domain, strings: words),
            saveTitle: isNew ? words.create : words.update,
            isNew: isNew,
            needsChange: !isNew,
            validate: { data in
                RegistriesHelperForm.canSave(data, domain: domain, isNew: isNew) ? nil : words.requiredError
            },
            save: { await save($0) },
            deletion: deletion,
            onDone: onDone,
            header: { _ in EmptyView() },
            footer: { footer($0) }
        )
    }

    private var helperId: String? {
        item?["id"]?.stringValue
    }

    private var isNew: Bool {
        helperId == nil
    }

    private var helperName: String {
        name ?? item?["name"]?.stringValue ?? strings.helpers.typeName(domain)
    }

    private var fields: [HADashboardFormField] {
        var fields = RegistriesHelperForm.fields(for: domain, strings: strings.helpers, isNew: isNew)
        if isNew, domain == .schedule {
            fields.append(HADashboardFormField(
                name: Self.hasBlocksField,
                kind: .grid(fields: [], flatten: true),
                isRequired: true
            ))
        }
        return fields
    }

    private var initialData: [String: HADashboardValue] {
        var data = RegistriesHelperForm.data(of: item, domain: domain)
        if domain == .schedule, RegistriesScheduleWeek(data).hasBlocks {
            data[Self.hasBlocksField] = .bool(true)
        }
        return data
    }

    @ViewBuilder
    private func footer(_ data: Binding<[String: HADashboardValue]>) -> some View {
        switch domain {
        case .inputSelect:
            RegistriesHelperOptionsEditor(options: Binding(
                get: { data.wrappedValue["options"]?.stringArrayValue ?? [] },
                set: { data.wrappedValue["options"] = .array($0.map(HADashboardValue.string)) }
            ))
            if isNew {
                DashboardSelectorView(
                    selector: .area(HADashboardPlaceSelector()),
                    value: Binding(
                        get: { data.wrappedValue[RegistriesHelperForm.areaField] },
                        set: { data.wrappedValue[RegistriesHelperForm.areaField] = $0 }
                    ),
                    label: strings.helpers.area
                )
            }
        case .schedule:
            RegistriesScheduleEditor(week: Binding(
                get: { RegistriesScheduleWeek(data.wrappedValue) },
                set: { week in
                    var changed = data.wrappedValue.merging(week.values) { _, day in day }
                    changed[Self.hasBlocksField] = week.hasBlocks ? .bool(true) : nil
                    data.wrappedValue = changed
                }
            ))
        default:
            EmptyView()
        }
    }

    /// Asks as the helpers' list does before it deletes one (`ha-config-helpers.ts`).
    private var deletion: RegistriesDeletion? {
        guard let helperId else {
            return nil
        }
        let words = strings.helpers
        return RegistriesDeletion(
            button: words.delete,
            title: words.deleteConfirmTitle,
            text: words.deleteConfirmText(helperName),
            confirm: strings.delete,
            run: {
                await host.registriesError(.deleteHelper(domain, id: helperId))
                    .map { $0.isEmpty ? words.deleteFailed : $0 }
            }
        )
    }

    // MARK: Sending

    private func save(_ data: [String: HADashboardValue]) async -> String? {
        var created = createdId
        if created == nil {
            switch await host.registries(RegistriesHelperForm.request(data, domain: domain, item: item)) {
            case let .failure(error):
                return error.message ?? ""
            case let .success(helper):
                created = helper["id"]?.stringValue
            }
        }
        // `createdEntity.id && area`: only a new helper has an area to save.
        guard isNew, let created, let areaId = data[RegistriesHelperForm.areaField]?.stringValue, !areaId.isEmpty else {
            return nil
        }
        createdId = created
        return await saveArea(areaId, ofHelper: created).map(strings.helpers.errorSavingEntity)
    }

    /// Puts the new helper's entity in an area, then gives it the entity id its area now makes for
    /// it (`_saveArea`, `updateEntitiesArea`). What went wrong, `nil` once done.
    private func saveArea(_ areaId: String, ofHelper helperId: String) async -> String? {
        guard let entityId = await entityId(ofHelper: helperId) else {
            return strings.helpers.entityNotFound
        }
        if let failure = await host.registriesError(
            .updateEntity(entityId: entityId, changes: ["area_id": .string(areaId)])
        ) {
            return failure.isEmpty ? strings.unknownError : failure
        }
        switch await host.registries(.automaticEntityIds(entityIds: [entityId])) {
        case let .failure(error):
            return error.message ?? strings.unknownError
        case let .success(ids):
            guard let newId = ids[entityId]?.stringValue, newId != entityId else {
                return nil
            }
            return await host.registriesError(
                .updateEntity(entityId: entityId, changes: ["new_entity_id": .string(newId)])
            ).map { $0.isEmpty ? strings.unknownError : $0 }
        }
    }

    /// The entity of a helper just created (`_findEntityId`): the one named after the helper's id
    /// when it is the helper's, else the one of the registry with the helper's id as unique id.
    private func entityId(ofHelper helperId: String) async -> String? {
        let guess = "\(domain.rawValue).\(helperId)"
        if case let .success(entry) = await host.registries(.entity(entityId: guess)),
           RegistriesHelperForm.isEntity(entry, ofHelper: helperId, domain: domain) {
            return entry["entity_id"]?.stringValue ?? guess
        }
        guard case let .success(list) = await host.config(.entities) else {
            return nil
        }
        return ConfigEntity.list(from: list)
            .first { $0.platform == domain.rawValue && $0.uniqueId == helperId }?
            .entityId
    }
}

#Preview("New") {
    NavigationStack {
        RegistriesHelperEditor(host: DashboardRegistriesPreviewHost(), domain: .inputNumber)
    }
}

#Preview("Schedule") {
    NavigationStack {
        RegistriesHelperEditor(
            host: DashboardRegistriesPreviewHost(),
            domain: .schedule,
            item: RegistriesPreviewFixtures.helper(.schedule)
        )
    }
}
