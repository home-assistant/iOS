import SwiftUI

/// The colour button of a light: its colour inside the ring of all colours.
struct WatchEntityColorSwatch: View {
    let color: Color
    var diameter: CGFloat = 36

    var body: some View {
        Circle()
            .fill(color)
            .overlay { Circle().strokeBorder(.white, lineWidth: 2) }
            .padding(3)
            .background(
                AngularGradient(colors: [.red, .yellow, .green, .cyan, .blue, .purple, .red], center: .center),
                in: Circle()
            )
            .frame(width: diameter, height: diameter)
    }
}

#Preview {
    WatchEntityColorSwatch(color: .orange)
}
