#if !os(watchOS)
import HAIconic
import SwiftUI

/// A zone's marker on a map: a 36-point disc in its colour, with its icon or its initials. The
/// SwiftUI counterpart of the frontend's `zone-marker`.
struct HAMapZoneMarker: View {
    let label: String
    let icon: MaterialDesignIcons?
    let color: Color

    var body: some View {
        ZStack {
            Circle().fill(color)
            Circle().strokeBorder(Color.haCardBackground, lineWidth: 2)
            Group {
                if let icon {
                    MaterialDesignIconsImage(icon: icon, size: 24)
                } else {
                    Text(label)
                        .font(.system(size: 12, weight: .medium))
                }
            }
            .foregroundStyle(ColorContrast.contrastingForeground(on: color))
        }
        .frame(width: 36, height: 36)
        .shadow(color: .black.opacity(0.08), radius: 1, y: 1)
        .shadow(color: .black.opacity(0.12), radius: 1.5, y: 1)
    }
}

#Preview {
    HStack {
        HAMapZoneMarker(label: "Ho", icon: .homeIcon, color: .haPrimary)
        HAMapZoneMarker(label: "WP", icon: nil, color: .orange)
    }
    .padding()
}
#endif
