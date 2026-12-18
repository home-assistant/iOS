#if !os(watchOS)
import SwiftUI

/// The bar under an entity's settings: Delete on one side, Update on the other. The `.buttons` of
/// the frontend's `entity-registry-settings`.
///
/// Delete asks first, and the question stays on the button that asks it.
public struct HAMoreInfoSettingsButtons: View {
    @State private var isConfirmingDelete = false

    private let deleteTitle: String
    private let updateTitle: String
    private let deleteConfirmation: String
    private let cancelTitle: String
    private let canDelete: Bool
    private let canUpdate: Bool
    private let isSaving: Bool
    private let onDelete: () -> Void
    private let onUpdate: () -> Void

    /// - Parameters:
    ///   - deleteConfirmation: the question asked before the entity is deleted.
    ///   - isSaving: a change is on its way to the server: Update turns, and neither button works.
    public init(
        deleteTitle: String,
        updateTitle: String,
        deleteConfirmation: String,
        cancelTitle: String,
        canDelete: Bool,
        canUpdate: Bool,
        isSaving: Bool = false,
        onDelete: @escaping () -> Void,
        onUpdate: @escaping () -> Void
    ) {
        self.deleteTitle = deleteTitle
        self.updateTitle = updateTitle
        self.deleteConfirmation = deleteConfirmation
        self.cancelTitle = cancelTitle
        self.canDelete = canDelete
        self.canUpdate = canUpdate
        self.isSaving = isSaving
        self.onDelete = onDelete
        self.onUpdate = onUpdate
    }

    public var body: some View {
        HAMoreInfoFooter {
            Button(deleteTitle) {
                isConfirmingDelete = true
            }
            .buttonStyle(.haCompact(.danger, appearance: .plain))
            .disabled(!canDelete || isSaving)
            .confirmationDialog(deleteConfirmation, isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                Button(deleteTitle, role: .destructive, action: onDelete)
                Button(cancelTitle, role: .cancel) {}
            }
            Spacer(minLength: DesignSystem.Spaces.two)
            Button(action: onUpdate) {
                if isSaving {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(updateTitle)
                }
            }
            .buttonStyle(.haCompact())
            .disabled(!canUpdate || isSaving)
        }
    }
}

#Preview {
    VStack {
        Spacer()
        HAMoreInfoSettingsButtons(
            deleteTitle: "Delete",
            updateTitle: "Update",
            deleteConfirmation: "Delete Ceiling?",
            cancelTitle: "Cancel",
            canDelete: true,
            canUpdate: true,
            onDelete: {},
            onUpdate: {}
        )
    }
}

extension HAMoreInfoSettingsButtons: FrontendComponent {
    public static var frontendComponentName: String {
        "entity-registry-settings"
    }

    public static var frontendComponentVersion: String {
        "2026-11-25"
    }
}
#endif
