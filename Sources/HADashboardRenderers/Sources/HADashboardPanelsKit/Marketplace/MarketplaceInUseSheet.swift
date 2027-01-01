import HADashboardUIKit
import SwiftUI

/// Says that an integration is set up, so that it cannot be uninstalled yet, and offers to delete
/// its config entries with it (`dialog-marketplace-in-use`).
struct MarketplaceInUseSheet: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @State private var question: IntegrationConfirmation?
    let use: MarketplaceInUse
    let onDelete: () -> Void
    let onOpenIntegration: (_ domain: String) -> Void

    init(
        use: MarketplaceInUse,
        onDelete: @escaping () -> Void,
        onOpenIntegration: @escaping (_ domain: String) -> Void
    ) {
        self.use = use
        self.onDelete = onDelete
        self.onOpenIntegration = onOpenIntegration
    }

    var body: some View {
        NavigationStack {
            HAInsetList {
                Section {
                    Text(strings.dialogInUseMessage(use.repository.name))
                        .haFont(.body)
                        .haTextStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Section {
                    ForEach(use.entries, id: \.entryId) { entry in
                        VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                            Text(entry.title.isEmpty ? use.repository.name : entry.title)
                                .haFont(.body)
                                .haTextStyle(.primary)
                            if entry.isIgnored {
                                Text(strings.dialogInUseIgnored)
                                    .haFont(.footnote)
                                    .haTextStyle(.secondary)
                            }
                        }
                        .accessibilityElement(children: .combine)
                    }
                }
                Section {
                    if let domain = use.repository.integrationDomain {
                        Button(strings.dialogInUseViewIntegration) {
                            onOpenIntegration(domain)
                        }
                    }
                    Button(strings.dialogInUseDeleteAndUninstall, role: .destructive) {
                        question = IntegrationConfirmation(
                            title: strings.dialogInUseConfirmTitle(use.repository.name),
                            text: strings.dialogInUseConfirmMessage(use.entries.count, use.repository.name),
                            confirm: strings.dialogInUseDeleteAndUninstall
                        ) {
                            onDelete()
                        }
                    }
                }
                .haFont(.body)
            }
            .navigationTitle(strings.dialogInUseTitle(use.repository.name))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
            }
        }
        .integrationConfirmation($question)
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    Color.clear.sheet(isPresented: .constant(true)) {
        MarketplaceInUseSheet(use: MarketplaceInUse(
            repository: MarketplaceRepository(
                id: "1", name: "Solar Forecast Plus", fullName: "a/b", type: .integration, domain: "solar"
            ),
            entries: DashboardMarketplacePreviewServer.entries
        )) {} onOpenIntegration: { _ in }
    }
}
