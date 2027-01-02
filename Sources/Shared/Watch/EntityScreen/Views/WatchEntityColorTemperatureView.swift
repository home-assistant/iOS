import SwiftUI

/// Warm to cool across the whole screen, with the temperature it is set to in kelvin. It only draws:
/// the watch moves the handle.
public struct WatchEntityColorTemperatureView: View {
    let range: ClosedRange<Double>
    let kelvin: Double

    /// Warm to cool, as the frontend paints the same control.
    static let gradient: [Color] = [
        Color(red: 1, green: 0.655, blue: 0.341),
        .white,
        Color(red: 0.749, green: 0.867, blue: 1),
    ]

    public init(range: ClosedRange<Double>, kelvin: Double) {
        self.range = range
        self.kelvin = kelvin
    }

    public var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let span = max(range.upperBound - range.lowerBound, 1)
            let fraction = CGFloat(min(max((kelvin - range.lowerBound) / span, 0), 1))
            ZStack {
                LinearGradient(colors: Self.gradient, startPoint: .leading, endPoint: .trailing)
                LinearGradient(colors: [.black.opacity(0.4), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 64)
                    .frame(maxHeight: .infinity, alignment: .top)
                Capsule()
                    .fill(.white)
                    .overlay { Capsule().strokeBorder(.black.opacity(0.3), lineWidth: 1.5) }
                    .frame(width: 12, height: size.height * 0.45)
                    .shadow(color: .black.opacity(0.3), radius: 4)
                    .position(x: 16 + (size.width - 32) * fraction, y: size.height / 2)
                HStack(alignment: .firstTextBaseline, spacing: 3) {
                    Text(verbatim: "\(Int(kelvin.rounded()))").font(.system(size: 40, weight: .medium))
                    Text(verbatim: "K").font(.system(size: 22, weight: .medium)).opacity(0.55)
                }
                .foregroundStyle(.black)
                .position(x: size.width / 2, y: size.height * 0.82)
            }
        }
        .ignoresSafeArea()
    }

    /// The temperature a touch asks for, to the nearest 50 kelvin.
    public static func kelvin(atX x: CGFloat, width: CGFloat, range: ClosedRange<Double>) -> Double {
        let fraction = width > 32 ? Double(min(max((x - 16) / (width - 32), 0), 1)) : 0
        let raw = range.lowerBound + (range.upperBound - range.lowerBound) * fraction
        return min(max((raw / 50).rounded() * 50, range.lowerBound), range.upperBound)
    }
}

#Preview {
    WatchEntityColorTemperatureView(range: 2000 ... 6500, kelvin: 3200)
        .frame(width: 208, height: 248)
}
