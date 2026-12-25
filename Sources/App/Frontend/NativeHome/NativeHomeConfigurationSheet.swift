import Shared
import SwiftUI

/// The Native Home configuration in a sheet over the dashboard, for trying its alternatives
/// without leaving the screen they change. Half height to begin with, so the dashboard shows above.
struct NativeHomeConfigurationSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            NativeHomeConfigurationView()
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton(alternativeAction: { dismiss() })
                            .tint(.primary)
                    }
                }
        }
        .haSoftTopEdge()
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    Color.clear
        .sheet(isPresented: .constant(true)) {
            NativeHomeConfigurationSheet()
        }
}
