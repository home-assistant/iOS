import SwiftUI

/// The bar under an entity's settings: Delete on one side, Update on the other, over a line. The
/// `.buttons` of the frontend's `entity-registry-settings`.
struct DashboardMoreInfoSettingsButtons: View {
    @EnvironmentObject private var context: DashboardContext
    @State private var isConfirmingDelete = false

    /// What the entity is called, for the question asked before it is deleted.
    let entityName: String
    let canDelete: Bool
    let canUpdate: Bool
    let isSaving: Bool
    let onDelete: () -> Void
    let onUpdate: () -> Void

    var body: some View {
        HStack {
            Button(context.strings.settingsDelete) {
                isConfirmingDelete = true
            }
            .buttonStyle(.haCompact(.danger, appearance: .plain))
            .disabled(!canDelete || isSaving)
            // The question stays on the button that asks it.
            .confirmationDialog(
                context.strings.settingsDeleteConfirmation(entityName),
                isPresented: $isConfirmingDelete,
                titleVisibility: .visible
            ) {
                Button(context.strings.settingsDelete, role: .destructive, action: onDelete)
                Button(context.strings.cancel, role: .cancel) {}
            }
            Spacer(minLength: DesignSystem.Spaces.two)
            Button(action: onUpdate) {
                if isSaving {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(context.strings.settingsUpdate)
                }
            }
            .buttonStyle(.haCompact())
            .disabled(!canUpdate || isSaving)
        }
        .padding(DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity)
        .background(Color.haCardBackground.ignoresSafeArea(edges: .bottom))
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.haDivider)
                .frame(height: 1)
        }
    }
}

#Preview {
    VStack {
        Spacer()
        DashboardMoreInfoSettingsButtons(
            entityName: "Ceiling",
            canDelete: false,
            canUpdate: true,
            isSaving: false,
            onDelete: {},
            onUpdate: {}
        )
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
