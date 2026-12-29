import SwiftUI

/// Leaves the look of a row to the row, which is the same whether it can be selected or not.
struct TVSettingsRowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

#Preview {
    Button("Sign out") {}
        .buttonStyle(TVSettingsRowButtonStyle())
}
