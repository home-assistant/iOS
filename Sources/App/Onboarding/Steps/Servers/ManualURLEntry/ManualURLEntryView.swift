import Shared
import SwiftUI

struct ManualURLEntryView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var urlString: String
    @FocusState private var isFieldFocused: Bool
    @State private var showInvalidURLError = false

    let connectAction: (URL) -> Void

    init(initialURL: String = "", connectAction: @escaping (URL) -> Void) {
        self._urlString = State(initialValue: initialURL)
        self.connectAction = connectAction
    }

    // Centralized schemes to avoid hardcoded duplication
    private enum URLScheme: String, CaseIterable {
        case http = "http://"
        case https = "https://"
    }

    // Use the length of the shortest scheme to determine activation threshold
    private let minCharsToActivateSection = URLScheme.allCases.map(\.rawValue.count).min() ?? 0

    var body: some View {
        // On Mac Catalyst this view is pushed as a page (the navigation bar provides Back), while
        // iOS presents it as a sheet that brings its own navigation chrome and close button.
        if Current.isCatalyst {
            content
        } else {
            NavigationView {
                content
                    .toolbar {
                        ToolbarItem(placement: .topBarTrailing) {
                            CloseButton {
                                dismiss()
                            }
                        }
                    }
            }
            .navigationViewStyle(.stack)
        }
    }

    private var content: some View {
        BaseOnboardingView(
            illustration: {
                Image(.Onboarding.pencil)
            },
            title: L10n.Onboarding.ManualUrlEntry.title,
            primaryDescription: "",
            content: {
                VStack {
                    HATextField(
                        placeholder: L10n.Onboarding.ManualSetup.TextField.placeholder,
                        text: $urlString,
                        isFocused: $isFieldFocused
                    )
                    .keyboardType(.URL)
                    .textContentType(.URL)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .submitLabel(.go)
                    .onSubmit(connect)
                    .onAppear {
                        isFieldFocused = true
                    }

                    httpOrHttpsSection
                }
            },
            primaryActionTitle: L10n.Onboarding.ManualUrlEntry.PrimaryAction.title,
            primaryAction: connect,
            primaryActionIdentifier: AccessibilityIdentifier.onboardingManualEntryConnect.rawValue
        )
        .navigationBarTitleDisplayMode(.inline)
        .alert(isPresented: $showInvalidURLError) {
            Alert(
                title: Text(verbatim: L10n.Onboarding.ManualSetup.InputError.title),
                message: Text(verbatim: L10n.Onboarding.ManualSetup.InputError.message),
                dismissButton: .default(Text(verbatim: L10n.okLabel))
            )
        }
    }

    private func connect() {
        let trimmedURL = urlString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedURL.isEmpty else { return }
        if let url = URL(string: trimmedURL) {
            connectAction(url)
            dismiss()
        } else {
            showInvalidURLError = true
        }
    }

    // View which displays helpers to add http or https to the URL
    @ViewBuilder
    private var httpOrHttpsSection: some View {
        let cleanedURL = urlString.lowercased().trimmingCharacters(in: .whitespacesAndNewlines)

        // Check if the input already starts with any of our supported schemes
        let hasSupportedScheme = URLScheme.allCases.contains { cleanedURL.hasPrefix($0.rawValue) }

        if !cleanedURL.isEmpty,
           !hasSupportedScheme,
           cleanedURL.count >= minCharsToActivateSection {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                Text(L10n.Onboarding.ManualSetup.HelperSection.title)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .padding(.top, DesignSystem.Spaces.two)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                ForEach(URLScheme.allCases, id: \.rawValue) { scheme in
                    Button(action: {
                        urlString = scheme.rawValue + urlString
                    }, label: {
                        Text(verbatim: scheme.rawValue + urlString)
                    })
                    .frame(alignment: .leading)
                }
            }
            .buttonStyle(.outlinedButton)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

#Preview {
    VStack {}
        .sheet(isPresented: .constant(true)) {
            ManualURLEntryView { _ in
            }
        }
}
