import Shared
import SwiftUI

/// Picks any colour for a light on the wheel: drag the handle, then confirm.
struct WatchEntityColorWheelPage: View {
    @State private var hue: Double
    @State private var saturation: Double
    private let onConfirm: (WatchEntityCommand) -> Void
    private let onCancel: () -> Void

    init(
        colors: WatchEntityColors?,
        onConfirm: @escaping (WatchEntityCommand) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self._hue = State(initialValue: colors?.hue ?? 0)
        self._saturation = State(initialValue: colors?.saturation ?? 0)
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }

    var body: some View {
        GeometryReader { proxy in
            WatchEntityColorWheelView(hue: hue, saturation: saturation)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { gesture in
                    let size = CGSize(
                        width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                        height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
                    )
                    let picked = WatchEntityColorWheelView.color(at: gesture.location, in: size)
                    hue = picked.hue
                    saturation = picked.saturation
                })
        }
        .ignoresSafeArea()
        .modifier(WatchEntityConfirmBar(onCancel: onCancel, onConfirm: {
            onConfirm(WatchEntityColors.command(hue: hue, saturation: saturation))
        }))
    }
}

#Preview {
    NavigationStack {
        WatchEntityColorWheelPage(colors: nil, onConfirm: { _ in }, onCancel: {})
    }
}
