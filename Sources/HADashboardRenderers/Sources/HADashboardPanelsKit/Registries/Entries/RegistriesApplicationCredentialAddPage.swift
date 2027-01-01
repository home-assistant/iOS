import HADashboardUIKit
import SwiftUI

/// The dialog that adds application credentials (`dialog-add-application-credential`): what OAuth
/// credentials are, with the link to their documentation, the integration they are for, what that
/// integration says of its credentials, then their name, client id and client secret.
struct RegistriesApplicationCredentialAddPage<Host: DashboardRegistriesHost>: View {
    @Environment(\.registriesStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject var host: Host
    /// Words of the server's the page is given rather than reads, for previews and tests.
    var words: [String: String] = [:]
    var onDone: () -> Void = {}
    @State private var config: RegistriesApplicationCredentialsConfig?
    @State private var hasFailed = false
    @State private var translations: [String: String] = [:]

    var body: some View {
        Group {
            if let config {
                form(config)
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.loadFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(strings.entries.credentialEditorCaption)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await load()
        }
    }

    private func form(_ config: RegistriesApplicationCredentialsConfig) -> some View {
        let fields = RegistriesApplicationCredentialEditor.fields(
            integrations: config.domains.map { ($0, context.presenter.integrationName($0)) }
        )
        let labels = RegistriesApplicationCredentialEditor.labels(strings.entries)
        let helpers = RegistriesApplicationCredentialEditor.helpers(strings.entries)
        // The integration is the page's own field; the others follow what the integration says.
        return RegistriesFormPage(
            host: host,
            title: strings.entries.credentialEditorCaption,
            fields: Array(fields.prefix(1)),
            data: [:],
            labels: labels,
            saveTitle: strings.entries.credentialAdd,
            isNew: true,
            validate: { data in
                RegistriesApplicationCredentialEditor.request(data) == nil ? strings.required : nil
            },
            save: { data in
                guard let request = RegistriesApplicationCredentialEditor.request(data) else {
                    return strings.required
                }
                return await host.registriesError(request)
            },
            onDone: onDone,
            header: { _ in
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(strings.entries.credentialEditorDescription)
                    if let url = RegistriesApplicationCredentialEditor.documentationURL {
                        Link(destination: url) {
                            Label(strings.entries.credentialViewDocumentation, systemSymbol: .arrowUpRightSquare)
                                .labelStyle(.titleAndIcon)
                        }
                    }
                }
                .haFont(.subheadline)
            },
            footer: { data in
                if let domain = data.wrappedValue["domain"]?.stringValue,
                   let description = config.description(of: domain, translations: translations) {
                    HAMarkdownText(description)
                }
                DashboardFormView(
                    fields: Array(fields.dropFirst()),
                    data: data,
                    label: { field, _ in labels[field.name] ?? field.name },
                    helper: { field, _ in helpers[field.name] }
                )
            }
        )
    }

    private func load() async {
        guard case let .success(value) = await host.registries(.applicationCredentialsConfig),
              let read = RegistriesApplicationCredentialsConfig(value: value) else {
            hasFailed = true
            return
        }
        var found = context.presenter.wording.translations.merging(words) { _, given in given }
        let request = DataEntryFlowServerRequest.translations(
            category: .applicationCredentials,
            integrations: read.domains
        )
        if !read.domains.isEmpty, case let .success(answer) = await host.dataEntryFlow(request) {
            for (key, word) in answer["resources"]?.objectValue ?? answer.objectValue ?? [:] {
                if let word = word.stringValue, found[key] == nil {
                    found[key] = word
                }
            }
        }
        translations = found
        hasFailed = false
        config = read
    }
}

#Preview {
    let host = DashboardRegistriesPreviewHost()
    return NavigationStack {
        RegistriesApplicationCredentialAddPage(host: host, words: RegistriesPreviewFixtures.credentialWords)
    }
    .environmentObject(host.context)
}
