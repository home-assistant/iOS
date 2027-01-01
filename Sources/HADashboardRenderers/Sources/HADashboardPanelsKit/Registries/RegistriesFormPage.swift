import HADashboardUIKit
import SwiftUI

/// An editor of the registries, as the frontend's detail dialogs are (`dialog-area-registry-detail`,
/// `dialog-label-detail`…): under the system's bar with the editor's title, what the server said
/// was wrong, the form, what the caller adds under it, the button that saves at the bottom and,
/// for something that exists, the button that deletes it after asking.
///
/// It is shown in a navigation stack of its own, in a sheet (``SwiftUICore/View/registriesSheet``),
/// with a close button in the bar, or "Cancel" when it changes what exists; pushed on a stack
/// (`\.registriesIsPushed`), the stack's back button is its way out instead. It leaves once the
/// server took the change, and `onDone` is told.
struct RegistriesFormPage<Host: DashboardRegistriesHost, Header: View, Footer: View>: View {
    @Environment(\.registriesStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.registriesIsPushed) private var isPushed
    @ObservedObject private var host: Host
    @State private var data: [String: HADashboardValue]
    @State private var error: String?
    @State private var isSending = false
    /// A picture is on its way to the server: saved now, the form would go without it.
    @State private var isInsetBusy = false
    @State private var isAskingToDelete = false
    @State private var sources = DashboardSelectorSources()
    private let initialData: [String: HADashboardValue]
    private let title: String
    private let fields: [HADashboardFormField]
    private let labels: [String: String]
    private let helpers: [String: String]
    private let saveTitle: String
    private let isNew: Bool
    private let needsChange: Bool
    private let validate: ([String: HADashboardValue]) -> String?
    private let save: ([String: HADashboardValue]) async -> String?
    private let deletion: RegistriesDeletion?
    private let onDone: () -> Void
    private let inset: RegistriesFormInset?
    private let header: ([String: HADashboardValue]) -> Header
    private let footer: (Binding<[String: HADashboardValue]>) -> Footer

    /// - Parameters:
    ///   - labels: What each field is called, by its name.
    ///   - helpers: What each field is for, by its name.
    ///   - isNew: Whether the form makes something, rather than changing what exists.
    ///   - needsChange: Whether the save button waits for something to be changed, as the
    ///     frontend's does for what exists.
    ///   - validate: What is wrong with the form before it is sent, `nil` when nothing is.
    ///   - save: Sends the form and says what went wrong: `nil` once the server took it.
    ///   - onDone: Called once the server took the change or deleted the item.
    ///   - failure: What the page says went wrong from the start, for a preview or a test of it.
    init(
        host: Host,
        title: String,
        fields: [HADashboardFormField],
        data: [String: HADashboardValue],
        labels: [String: String] = [:],
        helpers: [String: String] = [:],
        saveTitle: String,
        isNew: Bool = false,
        needsChange: Bool = false,
        validate: @escaping ([String: HADashboardValue]) -> String? = { _ in nil },
        save: @escaping ([String: HADashboardValue]) async -> String?,
        deletion: RegistriesDeletion? = nil,
        onDone: @escaping () -> Void = {},
        failure: String? = nil,
        inset: RegistriesFormInset? = nil,
        @ViewBuilder header: @escaping ([String: HADashboardValue]) -> Header,
        @ViewBuilder footer: @escaping (Binding<[String: HADashboardValue]>) -> Footer
    ) {
        self.host = host
        _error = State(initialValue: failure)
        self.inset = inset
        self.title = title
        self.fields = fields
        _data = State(initialValue: data)
        self.initialData = data
        self.labels = labels
        self.helpers = helpers
        self.saveTitle = saveTitle
        self.isNew = isNew
        self.needsChange = needsChange
        self.validate = validate
        self.save = save
        self.deletion = deletion
        self.onDone = onDone
        self.header = header
        self.footer = footer
    }

    var body: some View {
        HAFormPage {
            if let error {
                Section {
                    HAAlertView(error.isEmpty ? strings.unknownError : error, alertType: .error)
                }
            }
            header(data)
            Section {
                form(fieldsBeforeInset)
            }
            if let inset {
                Section {
                    inset.content($data, $isInsetBusy)
                }
                let fields = Array(fields.dropFirst(fieldsBeforeInset.count))
                if !fields.isEmpty {
                    Section {
                        form(fields)
                    }
                }
            }
            footer($data)
            if let deletion {
                Section {
                    HAFormButton(deletion.button, role: .destructive) {
                        isAskingToDelete = true
                    }
                    .disabled(isSending)
                }
            }
        }
        .dashboardBottomButtons {
            Button {
                Task { await send() }
            } label: {
                Text(saveTitle)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryButton)
            .disabled(isSending || isInsetBusy || !canSave)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Pushed, the stack's back button is the way out.
            if !isPushed {
                ToolbarItem(placement: .cancellationAction) {
                    DashboardDismissButton(isNew: isNew, cancelTitle: strings.cancel)
                }
            }
        }
        .interactiveDismissDisabled(isSending || data != initialData)
        .alert(deletion?.title ?? "", isPresented: $isAskingToDelete, presenting: deletion) { deletion in
            Button(deletion.confirm, role: .destructive) {
                Task { await delete(deletion) }
            }
            Button(strings.cancel, role: .cancel) {}
        } message: { deletion in
            if let text = deletion.text {
                Text(text)
            }
        }
        .environment(\.dashboardSelectorSources, sources)
        .environmentObject(host.context)
        .task {
            sources = await RegistriesSelectorSources.load(from: host)
        }
        .onChange(of: data) { _ in
            error = nil
        }
    }

    /// The fields up to the one the inset follows: all of them when there is none.
    private var fieldsBeforeInset: [HADashboardFormField] {
        guard let inset, let index = fields.firstIndex(where: { $0.name == inset.after }) else {
            return fields
        }
        return Array(fields.prefix(through: index))
    }

    private func form(_ fields: [HADashboardFormField]) -> some View {
        DashboardFormView(
            fields: fields,
            data: $data,
            isDisabled: isSending,
            label: { field, _ in labels[field.name] ?? field.name },
            helper: { field, _ in helpers[field.name] }
        )
    }

    /// Nothing required is missing and, for what exists, something changed.
    private var canSave: Bool {
        HADashboardFormField.missingRequired(fields, in: trimmed).isEmpty && (!needsChange || data != initialData)
    }

    /// The form's values with a text that is only spaces read as empty, as the dialogs' `trim()`.
    private var trimmed: [String: HADashboardValue] {
        data.mapValues { value in
            value.stringValue.map { .string($0.trimmingCharacters(in: .whitespacesAndNewlines)) } ?? value
        }
    }

    private func send() async {
        if let invalid = validate(data) {
            error = invalid
            return
        }
        isSending = true
        defer { isSending = false }
        if let failure = await save(data) {
            error = failure
            return
        }
        onDone()
        dismiss()
    }

    private func delete(_ deletion: RegistriesDeletion) async {
        isSending = true
        defer { isSending = false }
        if let failure = await deletion.run() {
            error = failure
            return
        }
        onDone()
        dismiss()
    }
}

extension RegistriesFormPage where Header == EmptyView, Footer == EmptyView {
    init(
        host: Host,
        title: String,
        fields: [HADashboardFormField],
        data: [String: HADashboardValue],
        labels: [String: String] = [:],
        helpers: [String: String] = [:],
        saveTitle: String,
        isNew: Bool = false,
        needsChange: Bool = false,
        validate: @escaping ([String: HADashboardValue]) -> String? = { _ in nil },
        save: @escaping ([String: HADashboardValue]) async -> String?,
        deletion: RegistriesDeletion? = nil,
        onDone: @escaping () -> Void = {},
        inset: RegistriesFormInset? = nil
    ) {
        self.init(
            host: host,
            title: title,
            fields: fields,
            data: data,
            labels: labels,
            helpers: helpers,
            saveTitle: saveTitle,
            isNew: isNew,
            needsChange: needsChange,
            validate: validate,
            save: save,
            deletion: deletion,
            onDone: onDone,
            inset: inset,
            header: { _ in EmptyView() },
            footer: { _ in EmptyView() }
        )
    }
}

extension RegistriesFormPage where Footer == EmptyView {
    init(
        host: Host,
        title: String,
        fields: [HADashboardFormField],
        data: [String: HADashboardValue],
        labels: [String: String] = [:],
        helpers: [String: String] = [:],
        saveTitle: String,
        isNew: Bool = false,
        needsChange: Bool = false,
        validate: @escaping ([String: HADashboardValue]) -> String? = { _ in nil },
        save: @escaping ([String: HADashboardValue]) async -> String?,
        deletion: RegistriesDeletion? = nil,
        onDone: @escaping () -> Void = {},
        inset: RegistriesFormInset? = nil,
        @ViewBuilder header: @escaping ([String: HADashboardValue]) -> Header
    ) {
        self.init(
            host: host,
            title: title,
            fields: fields,
            data: data,
            labels: labels,
            helpers: helpers,
            saveTitle: saveTitle,
            isNew: isNew,
            needsChange: needsChange,
            validate: validate,
            save: save,
            deletion: deletion,
            onDone: onDone,
            inset: inset,
            header: header,
            footer: { _ in EmptyView() }
        )
    }
}

#Preview {
    NavigationStack {
        RegistriesFormPage(
            host: DashboardRegistriesPreviewHost(),
            title: "New label",
            fields: RegistriesLabelEditor.fields,
            data: [:],
            labels: RegistriesLabelEditor.labels(RegistriesStrings()),
            saveTitle: "Create",
            isNew: true,
            save: { _ in nil }
        )
    }
}
