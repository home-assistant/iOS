import HADashboardUIKit
import SwiftUI

/// Asks for the address of a repository on GitHub to add to the Marketplace.
struct MarketplaceAddFromLinkSheet<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.dismiss) private var dismiss
    @StateObject private var form: MarketplaceAddFromLinkModel<Host>

    init(model: DashboardMarketplaceModel<Host>) {
        self._form = StateObject(wrappedValue: MarketplaceAddFromLinkModel(model: model))
    }

    var body: some View {
        NavigationStack {
            HAInsetList {
                Section {
                    Text(strings.dialogCustomRepositoriesIntro)
                        .haFont(.body)
                        .haTextStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                    if !form.isGitHubConnected {
                        MarketplaceNoticeRow(strings.dialogCustomRepositoriesGitHubNeeded, kind: .info)
                    }
                    if let error = form.error {
                        MarketplaceNoticeRow(error, kind: .error)
                    }
                }
                fields
            }
            .navigationTitle(strings.dialogCustomRepositoriesTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.add) {
                        Task { await form.add(strings: strings) }
                    }
                    .disabled(!form.canAdd)
                }
            }
        }
        .marketplaceGitHubConnection(form.gitHub, host: form.model.host)
        .onChange(of: form.isAdded) { isAdded in
            if isAdded {
                dismiss()
            }
        }
    }

    @ViewBuilder
    private var fields: some View {
        Section {
            TextField(strings.dialogCustomRepositoriesLink, text: $form.link)
                .keyboardType(.URL)
                .textContentType(.URL)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .haFont(.body)
                .disabled(form.isWaiting)
            if form.isWaiting {
                ProgressView()
                    .frame(maxWidth: .infinity)
            }
        } footer: {
            Text(strings.dialogCustomRepositoriesLinkHelper)
        }
        if let detected = form.detected {
            Section {
                MarketplaceNoticeRow(
                    detected.count > 1
                        ? strings.dialogCustomRepositoriesTypeSeveral
                        : strings.dialogCustomRepositoriesTypeUnknown,
                    kind: .info
                )
                Picker(strings.dialogCustomRepositoriesType, selection: $form.type) {
                    if form.type == .unknown {
                        Text(DashboardMarketplaceStrings.nothing)
                            .tag(MarketplaceRepositoryType.unknown)
                    }
                    ForEach(form.types, id: \.self) { type in
                        Text(strings.name(of: type))
                            .tag(type)
                    }
                }
                .haFont(.body)
                .disabled(form.isWaiting)
            } footer: {
                Text(strings.dialogCustomRepositoriesTypeHelper)
            }
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return Color.clear.sheet(isPresented: .constant(true)) {
        MarketplaceAddFromLinkSheet(model: DashboardMarketplaceModel(host: host))
    }
}
