import SwiftUI

/// When something was on over the last day: the frontend's timeline, as one strip.
struct WatchEntityTimelineView: View {
    /// 0...1 ranges of the day.
    let periods: [ClosedRange<Double>]
    let color: Color
    /// Whether it is drawn over the entity's colour, where it has to be dark to show.
    let isOnColor: Bool

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(isOnColor ? Color.black.opacity(0.18) : Color.white.opacity(0.14))
                ForEach(periods.indices, id: \.self) { index in
                    Rectangle()
                        .fill(isOnColor ? Color.black.opacity(0.75) : color)
                        .frame(width: max(
                            2.5,
                            proxy.size.width * (periods[index].upperBound - periods[index].lowerBound)
                        ))
                        .offset(x: proxy.size.width * periods[index].lowerBound)
                }
            }
            .clipShape(Capsule())
        }
        .frame(height: 9)
        .accessibilityHidden(true)
    }
}

#Preview {
    WatchEntityTimelineView(periods: [0.1 ... 0.2, 0.6 ... 0.62, 0.9 ... 1], color: .orange, isOnColor: false)
        .padding()
        .background(.black)
}
