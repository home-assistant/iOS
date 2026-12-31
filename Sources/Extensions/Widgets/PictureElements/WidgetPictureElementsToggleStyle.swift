import SwiftUI

/// Shows the new state the moment the toggle is tapped, before the server has answered.
struct WidgetPictureElementsToggleStyle<Label: View>: ToggleStyle {
    let initialIsOn: Bool
    let label: (Bool) -> Label

    func makeBody(configuration: Configuration) -> some View {
        Button {
            configuration.isOn.toggle()
        } label: {
            label(configuration.isOn)
        }
        .buttonStyle(.plain)
        // A second tap before the reload would only repeat the first.
        .disabled(configuration.isOn != initialIsOn)
    }
}
