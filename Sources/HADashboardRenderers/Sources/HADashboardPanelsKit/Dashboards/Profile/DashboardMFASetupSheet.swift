import HADashboardUIKit
import SwiftUI

/// Setting up a multi-factor authentication module (`ha-mfa-module-setup-flow`) in a sheet: the
/// server's steps one after the other, each with what it says, its form, and what the server found
/// wrong with the answer; then that the module is set up, or why the set-up stopped. A step that
/// shows a QR code (an authenticator app's) has it drawn from the address the server gives.
public struct DashboardMFASetupSheet<Host: DashboardDashboardsHost>: View {
    @Environment(\.dashboardsStrings) private var strings
    @ObservedObject private var host: Host
    @State private var step: DataEntryFlowStep?
    @State private var data: [String: HADashboardValue] = [:]
    @State private var words = MFASetupWords()
    @State private var error: String?
    @State private var isLoading = false
    private let moduleId: String
    private let givenWords: MFASetupWords?
    private let onFinish: (_ isSetUp: Bool) -> Void

    /// - Parameters:
    ///   - words: the server's words for the set-up, for a host that already has them; otherwise
    ///     they are asked for through the host's flows (`frontend/get_translations`, category
    ///     `mfa_setup`, integration `auth`).
    ///   - onFinish: the sheet closed; whether the module is now set up, for the page to read the
    ///     user again.
    public init(
        host: Host,
        moduleId: String,
        words: MFASetupWords? = nil,
        onFinish: @escaping (_ isSetUp: Bool) -> Void = { _ in }
    ) {
        self.host = host
        self.moduleId = moduleId
        self.givenWords = words
        self.onFinish = onFinish
    }

    private var isForm: Bool {
        step?.type == .form
    }

    public var body: some View {
        NavigationStack {
            HAFormPage {
                if let error {
                    Section {
                        HAAlertView(error, alertType: .error)
                    }
                }
                if let step {
                    content(step)
                } else if error == nil {
                    HAFormNote {
                        ProgressView()
                            .frame(maxWidth: .infinity, minHeight: 200)
                    }
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .interactiveDismissDisabled(isForm && !data.isEmpty)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                if let step, isForm {
                    ToolbarItem(placement: .confirmationAction) {
                        if isLoading {
                            ProgressView()
                        } else {
                            Button(strings.profile.mfaSubmit) {
                                Task {
                                    await submit(step)
                                }
                            }
                            .disabled(!HADashboardFormField.missingRequired(step.dataSchema, in: data).isEmpty)
                        }
                    }
                }
            }
        }
        .haSoftTopEdge()
        .task {
            await start()
        }
        .onDisappear {
            onFinish(step?.type == .createEntry)
        }
    }

    private var title: String {
        guard let step else {
            return ""
        }
        switch step.type {
        case .abort: return strings.profile.mfaTitleAborted
        case .createEntry: return strings.profile.mfaTitleSuccess
        case .form: return words.title(handler: step.handler, stepId: step.stepId ?? "") ?? ""
        default: return ""
        }
    }

    @ViewBuilder
    private func content(_ step: DataEntryFlowStep) -> some View {
        switch step.type {
        case .abort:
            HAFormNote {
                HAMarkdownText(words.abortReason(handler: step.handler, reason: step.reason ?? "") ?? step.reason ?? "")
            }
        case .createEntry:
            HAFormNote(strings.profile.mfaStepDone(step.title ?? step.handler))
        case .form:
            let description = words.description(
                handler: step.handler,
                stepId: step.stepId ?? "",
                placeholders: step.descriptionPlaceholders
            )
            if !description.before.isEmpty {
                HAFormNote {
                    HAMarkdownText(description.before)
                }
            }
            if description.hasQRCode, let url = step.descriptionPlaceholders[MFASetupWords.urlPlaceholder] {
                HAFormNote {
                    HAQRCode(data: url)
                        .frame(maxWidth: 200)
                        .frame(maxWidth: .infinity)
                }
            }
            if !description.after.isEmpty {
                HAFormNote {
                    HAMarkdownText(description.after)
                }
            }
            DashboardFormView(
                fields: step.dataSchema,
                data: $data,
                errors: step.errors,
                isDisabled: isLoading,
                label: { field, _ in words.label(handler: step.handler, stepId: step.stepId ?? "", field: field.name) },
                error: { words.error(handler: step.handler, code: $0) }
            )
        default:
            EmptyView()
        }
    }

    private func start() async {
        guard step == nil else {
            return
        }
        if let givenWords {
            words = givenWords
        } else {
            let translations = await host.dataEntryFlow(.translations(
                category: MFASetupWords.category,
                integrations: [MFASetupWords.integration]
            ))
            words = MFASetupWords(value: try? translations.get())
        }
        await process(host.dashboards(.startMFASetup(moduleId: moduleId)))
    }

    private func submit(_ step: DataEntryFlowStep) async {
        isLoading = true
        error = nil
        defer { isLoading = false }
        await process(host.dashboards(.submitMFASetup(flowId: step.flowId, userInput: .object(data))))
    }

    /// `_processStep`: a step without errors is a new form, which starts empty.
    private func process(_ answer: Result<HADashboardValue, DashboardPanelError>) {
        switch answer {
        case let .success(value):
            guard let next = DataEntryFlowStep(value) else {
                error = strings.profile.mfaUnknownError
                return
            }
            if next.errors.isEmpty {
                data = HADashboardFormField.initialData(for: next.dataSchema)
            }
            step = next
        case let .failure(failure):
            error = failure.message ?? strings.profile.mfaUnknownError
        }
    }
}

#Preview {
    DashboardMFASetupSheet(
        host: DashboardPanelsPreviewHost(),
        moduleId: "totp",
        words: MFASetupWords(translations: DashboardsPreviewFixtures.mfaTranslations)
    )
}
