import HADashboardUIKit
import SwiftUI

/// A resource's details (`dialog-lovelace-resource-detail`) in a sheet: the frontend's warning
/// about what a resource can do, its address and its type, which the address's ending suggests
/// until one is chosen.
struct DashboardResourceDetailSheet<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var allStrings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    /// The resource that is changed; `nil` for a new one.
    let resource: DashboardResource?
    /// Says the resources changed.
    let onChange: () async -> Void

    @State private var url = ""
    @State private var type: DashboardResourceType?
    @State private var hasStarted = false
    @State private var isSubmitting = false
    @State private var error: String?

    private var strings: DashboardsManagementStrings {
        allStrings.management
    }

    private var isDirty: Bool {
        url != (resource?.url ?? "") || type != resource?.type
    }

    private var canSubmit: Bool {
        !url.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && type != nil && !isSubmitting && isDirty
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.three) {
                    HAAlertView(strings.resourceWarningText, title: strings.resourceWarningHeader, alertType: .warning)
                    if let error {
                        HAAlertView(error, alertType: .error)
                    }
                    DashboardFormView(
                        fields: fields,
                        data: data,
                        isDisabled: isSubmitting,
                        label: { field, _ in field.name == "url" ? strings.resourceURL : strings.resourceType }
                    )
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle(resource?.url ?? strings.newResource)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(isDirty)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    DashboardDismissButton(isNew: resource == nil, cancelTitle: allStrings.common.cancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    if isSubmitting {
                        ProgressView()
                    } else {
                        Button(resource == nil ? strings.create : strings.update) {
                            Task {
                                await submit()
                            }
                        }
                        .disabled(!canSubmit)
                    }
                }
            }
        }
        .haSoftTopEdge()
        .onAppear {
            guard !hasStarted else {
                return
            }
            hasStarted = true
            url = resource?.url ?? ""
            type = resource?.type
        }
    }

    private var fields: [HADashboardFormField] {
        let options = DashboardResourceType.offered(for: resource?.type).map {
            HADashboardSelectOption(value: $0.rawValue, label: strings.resourceTypeName($0))
        }
        return [
            HADashboardFormField(name: "url", kind: .selector(.text(HADashboardTextSelector())), isRequired: true),
            HADashboardFormField(
                name: "res_type",
                kind: .selector(.select(HADashboardSelectSelector(options: options))),
                isRequired: true
            ),
        ]
    }

    /// `_valueChanged`: until a type is chosen, the address's ending chooses it.
    private var data: Binding<[String: HADashboardValue]> {
        Binding(
            get: {
                var values: [String: HADashboardValue] = ["url": .string(url)]
                if let type {
                    values["res_type"] = .string(type.rawValue)
                }
                return values
            },
            set: { values in
                error = nil
                url = values["url"]?.stringValue ?? ""
                type = values["res_type"]?.stringValue.map(DashboardResourceType.init(serverValue:))
                    ?? DashboardResourceType.detected(fromURL: url)
            }
        )
    }

    private func submit() async {
        guard let type else {
            return
        }
        isSubmitting = true
        defer { isSubmitting = false }
        let request: DashboardsServerRequest = resource.map { .updateResource(id: $0.id, type: type, url: url) }
            ?? .createResource(type: type, url: url)
        switch await host.dashboards(request) {
        case .success:
            await onChange()
            dismiss()
        case let .failure(failure):
            error = failure.message ?? allStrings.common.unknownError
        }
    }
}

#Preview {
    let host = DashboardPanelsPreviewHost()
    return DashboardResourceDetailSheet(host: host, resource: nil, onChange: {})
        .environmentObject(host.context)
}
