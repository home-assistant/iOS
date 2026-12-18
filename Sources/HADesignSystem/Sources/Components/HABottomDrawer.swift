#if !os(watchOS)
import SwiftUI

/// A panel over the foot of a page that is dragged between a peek, half the page and nearly all
/// of it, without covering what is under the page's bars. The SwiftUI counterpart of the
/// frontend's `ha-snap-bottom-sheet`.
public struct HABottomDrawer<Content: View>: View {
    public typealias Position = HABottomDrawerPosition

    @Binding private var position: Position
    private let peekHeight: CGFloat
    private let content: Content
    @GestureState private var drag: CGFloat = 0

    /// - Parameter peekHeight: how much of it shows collapsed.
    public init(position: Binding<Position>, peekHeight: CGFloat = 96, @ViewBuilder content: () -> Content) {
        self._position = position
        self.peekHeight = peekHeight
        self.content = content()
    }

    public var body: some View {
        GeometryReader { proxy in
            let heights = heights(in: proxy.size.height)
            let currentHeight = min(max(height(of: position, heights: heights) - drag, peekHeight), heights.full)
            VStack(spacing: .zero) {
                Capsule()
                    .fill(Color(uiColor: .tertiaryLabel))
                    .frame(width: 36, height: 5)
                    .padding(.top, DesignSystem.Spaces.one)
                    .padding(.bottom, DesignSystem.Spaces.oneAndHalf)
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.spring(duration: 0.3)) {
                            position = position == .collapsed ? .half : .collapsed
                        }
                    }
                content
                    .frame(maxHeight: .infinity, alignment: .top)
            }
            .frame(height: currentHeight, alignment: .top)
            .frame(maxWidth: .infinity)
            .background(
                UnevenRoundedRectangle(topLeadingRadius: 28, topTrailingRadius: 28)
                    .fill(Color.haCardBackground)
                    .shadow(color: .black.opacity(0.15), radius: 8, y: -2)
                    .ignoresSafeArea(edges: .bottom)
            )
            .frame(maxHeight: .infinity, alignment: .bottom)
            .gesture(
                DragGesture()
                    .updating($drag) { value, state, _ in
                        state = value.translation.height
                    }
                    .onEnded { value in
                        let target = height(of: position, heights: heights) - value.predictedEndTranslation.height
                        let nearest = Position.allCases.min {
                            abs(height(of: $0, heights: heights) - target) <
                                abs(height(of: $1, heights: heights) - target)
                        } ?? position
                        withAnimation(.spring(duration: 0.3)) {
                            position = nearest
                        }
                    }
            )
        }
    }

    private func heights(in total: CGFloat) -> (half: CGFloat, full: CGFloat) {
        (total * 0.5, max(total - 48, total * 0.5))
    }

    private func height(of position: Position, heights: (half: CGFloat, full: CGFloat)) -> CGFloat {
        switch position {
        case .collapsed: peekHeight
        case .half: heights.half
        case .full: heights.full
        }
    }

    /// How much of the page a drawer at a position covers, for what is under it to keep clear.
    public static func coveredHeight(at position: Position, in total: CGFloat, peekHeight: CGFloat = 96) -> CGFloat {
        switch position {
        case .collapsed: peekHeight
        case .half, .full: total * 0.5
        }
    }
}

#Preview {
    ZStack {
        Color.green.opacity(0.3)
        HABottomDrawer(position: .constant(.half)) {
            Text(verbatim: "Drawer")
        }
    }
}
#endif
