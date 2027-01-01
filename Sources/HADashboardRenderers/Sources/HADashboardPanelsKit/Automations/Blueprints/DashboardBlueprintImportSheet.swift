import HADashboardUIKit
import SwiftUI

/// The sheet that imports a blueprint from an address (`dialog-import-blueprint`): the address,
/// then what the server read there (its name, what it says of itself, its content, the path it
/// is kept under), and the button that keeps it, which says so when it replaces one.
struct DashboardBlueprintImportSheet<Host: DashboardAutomationsHost>: View {
    @Environment(\.dashboardAutomationsStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @ObservedObject var host: Host
    let onImported: () -> Void
    @State private var url: String
    @State private var result: BlueprintImportResult?
    @State private var path = ""
    @State private var error: String?
    @State private var isWorking = false

    init(host: Host, url: String, onImported: @escaping () -> Void) {
        self.host = host
        self.onImported = onImported
        _url = State(initialValue: url)
    }

    var body: some View {
        let words = strings.blueprints
        NavigationStack {
            HAFormPage(spacing: DesignSystem.Spaces.two) {
                if let error {
                    Section {
                        HAAlertView(error.isEmpty ? words.failed : error, alertType: .error)
                    }
                }
                if let result {
                    preview(result)
                } else {
                    HAFormNote(words.importIntroduction)
                    HAInput(label: words.address, text: $url, keepsCase: true, type: .url, isDisabled: isWorking)
                }
            }
            .navigationTitle(result.map { words.importName($0.blueprint.name) } ?? words.importHeader)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                ToolbarItem(placement: .confirmationAction) {
                    if let result {
                        Button(result.exists ? words.saveOverride : words.save) {
                            Task { await save(result) }
                        }
                        .disabled(isWorking || path.isEmpty || result.validationErrors?.isEmpty == false)
                    } else {
                        Button(words.preview) {
                            Task { await load() }
                        }
                        .disabled(isWorking)
                    }
                }
            }
            .interactiveDismissDisabled(isWorking)
            .task {
                // An address the page was opened with is read at once.
                if !url.isEmpty, result == nil {
                    await load()
                }
            }
        }
        .haSoftTopEdge()
    }

    @ViewBuilder
    private func preview(_ result: BlueprintImportResult) -> some View {
        let words = strings.blueprints
        if let description = result.blueprint.description {
            HAFormNote {
                HAMarkdownText(description)
            }
        }
        if let errors = result.validationErrors, !errors.isEmpty {
            HAAlertView(title: words.unsupportedBlueprint, alertType: .error) {
                Text(errors.joined(separator: "\n"))
            } action: {
                EmptyView()
            }
        } else {
            if !BlueprintImportResult.isTrusted(url: result.blueprint.sourceURL ?? url) {
                Section {
                    HAAlertView(title: words.sourceWarningTitle, alertType: .warning) {
                        Text(words.sourceWarningDescription)
                    } action: {
                        EmptyView()
                    }
                }
            }
            if result.exists {
                Section {
                    HAAlertView(title: words.overrideTitle, alertType: .warning) {
                        Text(words.overrideDescription)
                    } action: {
                        EmptyView()
                    }
                }
            }
            HAInput(label: words.fileName, text: $path, isRequired: true, keepsCase: true, isDisabled: result.exists)
        }
        HAFormExpandable(title: words.rawBlueprint, description: words.rawBlueprintDescription) {
            HACodeText(result.rawData)
        }
    }

    private func load() async {
        let address = url.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !address.isEmpty else {
            error = strings.blueprints.errorNoURL
            return
        }
        isWorking = true
        defer { isWorking = false }
        switch await host.automations(.importBlueprint(url: address)) {
        case let .success(answer):
            if let imported = BlueprintImportResult(answer) {
                result = imported
                path = imported.suggestedFilename
                error = nil
            } else {
                error = ""
            }
        case let .failure(failure):
            error = failure.message ?? ""
        }
    }

    /// `blueprint/save` as the frontend sends it: the content as read, under the path typed, with
    /// where it came from, and leave to replace the one that is there when there is one.
    private func save(_ result: BlueprintImportResult) async {
        isWorking = true
        defer { isWorking = false }
        let request = AutomationsServerRequest.saveBlueprint(
            domain: result.blueprint.domain,
            path: path,
            yaml: result.rawData,
            sourceURL: result.blueprint.sourceURL,
            allowOverride: result.exists
        )
        switch await host.automations(request) {
        case .success:
            onImported()
            dismiss()
        case let .failure(failure):
            error = failure.message ?? ""
        }
    }
}

#Preview {
    DashboardBlueprintImportSheet(
        host: DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context),
        url: "https://github.com/home-assistant/core/blob/dev/homeassistant/components/automation/blueprints/"
            + "motion_light.yaml",
        onImported: {}
    )
    .environmentObject(DashboardConfigPreviewFixtures.context)
}
