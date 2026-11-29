import SwiftUI

struct CameraZoomableView<Content: View, Overlay: View>: View {
    @Environment(\.dismiss) private var dismiss

    @State private var zoom = CameraZoomState()

    private let controlsVisible: Binding<Bool>?
    private let content: Content
    private let overlay: Overlay

    init(
        controlsVisible: Binding<Bool>?,
        @ViewBuilder content: () -> Content,
        @ViewBuilder overlay: () -> Overlay
    ) {
        self.controlsVisible = controlsVisible
        self.content = content()
        self.overlay = overlay()
    }

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                content
                    .edgesIgnoringSafeArea(.all)
                    .scaleEffect(zoom.scale)
                    .offset(zoom.offset)
                overlay
                CameraZoomGestureOverlay(
                    onPinchBegan: { _ in zoom.pinchBegan() },
                    onPinchChanged: { zoom.pinchChanged(factor: $0, midpoint: $1, in: geometry.size) },
                    onPinchEnded: { withAnimation { zoom.pinchEnded(in: geometry.size) } },
                    onDoubleTap: { point in withAnimation(.spring()) { zoom.doubleTap(at: point, in: geometry.size) } }
                )
            }
            .background(.black)
            .simultaneousGesture(
                DragGesture()
                    .onChanged { zoom.dragChanged(translation: $0.translation, in: geometry.size) }
                    .onEnded { endDrag(by: $0.translation, in: geometry.size) }
            )
            .onTapGesture { withAnimation(.easeInOut(duration: 0.2)) { controlsVisible?.wrappedValue.toggle() } }
        }
    }

    /// Non-private for tests.
    func endDrag(by translation: CGSize, in containerSize: CGSize) {
        if zoom.dismisses(onDragBy: translation) {
            dismiss()
        } else {
            withAnimation(.spring()) { zoom.dragEnded(in: containerSize) }
        }
    }
}

#Preview {
    CameraZoomableView(controlsVisible: nil) {
        LinearGradient(colors: [.blue, .green], startPoint: .topLeading, endPoint: .bottomTrailing)
    } overlay: {
        Text(verbatim: "Pinch or double tap to zoom")
            .foregroundStyle(.white)
    }
}
