import SwiftUI

/// One of a light's preset colours, with a ring around it when it is the light's colour now.
struct WatchEntityColorPresetButton: View {
    let preset: WatchEntityColors.Preset
    let onPreset: (WatchEntityColors.Preset) -> Void

    func act() {
        onPreset(preset)
    }

    var body: some View {
        Button(action: act) {
            Circle()
                .fill(preset.color)
                .padding(preset.isSelected ? 4 : 0)
                .overlay {
                    if preset.isSelected {
                        Circle().strokeBorder(preset.color, lineWidth: 2.5)
                    }
                }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: preset.name))
        .accessibilityAddTraits(preset.isSelected ? .isSelected : [])
    }
}

#Preview {
    WatchEntityColorPresetButton(
        preset: .init(
            id: 0,
            name: "2700 K",
            color: .orange,
            isSelected: true,
            command: WatchEntityColors.command(kelvin: 2700)
        ),
        onPreset: { _ in }
    )
    .frame(width: 52, height: 52)
}
