#if !os(watchOS)
import SwiftUI

/// An entity's pin on a map: a framed avatar floating above its point, with a tail down to it,
/// and the point itself while it is selected. The SwiftUI counterpart of the frontend's floating
/// `ha-entity-marker`.
struct HAMapPin: View {
    /// Room around the marker for its shadows when it is flattened.
    private static let shadowMargin: CGFloat = 4

    let label: String
    let isSelected: Bool

    /// `--ha-marker-size`, and a quarter more when selected.
    private var frameSize: CGFloat {
        isSelected ? 60 : 48
    }

    /// From the frame to the point: the tail's 8, a gap of 4 and the 10-point dot.
    static let below: CGFloat = 8 + 4 + 10

    var body: some View {
        VStack(spacing: .zero) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.haCardBackground)
                Text(label)
                    .font(.system(size: 20))
                    .foregroundStyle(Color(uiColor: .label))
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                    .padding(3)
            }
            .frame(width: frameSize, height: frameSize)
            // The tail: the visible half of a 12-point square turned on its corner, 8 down.
            Path { path in
                path.move(to: .zero)
                path.addLine(to: CGPoint(x: 17, y: 0))
                path.addLine(to: CGPoint(x: 8.5, y: 8))
                path.closeSubpath()
            }
            .fill(Color.haCardBackground)
            .frame(width: 17, height: 8)
            Spacer().frame(height: 4)
            Circle()
                .fill(Color.haCardBackground)
                .frame(width: 10, height: 10)
                .opacity(isSelected ? 1 : 0)
        }
        .compositingGroup()
        .shadow(color: .black.opacity(0.08), radius: 1, y: 1)
        .shadow(color: .black.opacity(0.12), radius: 1.5, y: 1)
        // Flattened into one image, shadows included, so that a map moving many of them does not
        // draw each one's shadows again on every frame.
        .padding(Self.shadowMargin)
        .drawingGroup()
        .padding(-Self.shadowMargin)
        .accessibilityLabel(Text(label))
    }
}

#Preview {
    HStack(alignment: .bottom, spacing: 24) {
        HAMapPin(label: "AT", isSelected: false)
        HAMapPin(label: "BP", isSelected: true)
    }
    .padding()
    .background(Color.green.opacity(0.2))
}
#endif
