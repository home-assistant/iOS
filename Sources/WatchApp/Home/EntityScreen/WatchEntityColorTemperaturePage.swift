import Shared
import SwiftUI

/// Picks a colour temperature for a light: drag across the screen or turn the crown, then confirm.
struct WatchEntityColorTemperaturePage: View {
    private let range: ClosedRange<Double>
    @State private var kelvin: Double
    private let onConfirm: (WatchEntityCommand) -> Void
    private let onCancel: () -> Void

    init(
        colors: WatchEntityColors,
        range: ClosedRange<Double>,
        onConfirm: @escaping (WatchEntityCommand) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.range = range
        self._kelvin = State(initialValue: colors.temperature ?? range.lowerBound)
        self.onConfirm = onConfirm
        self.onCancel = onCancel
    }

    var body: some View {
        GeometryReader { proxy in
            WatchEntityColorTemperatureView(range: range, kelvin: kelvin)
                .contentShape(Rectangle())
                .gesture(DragGesture(minimumDistance: 0).onChanged { gesture in
                    kelvin = WatchEntityColorTemperatureView.kelvin(
                        atX: gesture.location.x,
                        width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                        range: range
                    )
                })
        }
        .ignoresSafeArea()
        .focusable()
        .digitalCrownRotation(
            $kelvin,
            from: range.lowerBound,
            through: range.upperBound,
            by: 50,
            sensitivity: .medium,
            isContinuous: false,
            isHapticFeedbackEnabled: true
        )
        .modifier(WatchEntityConfirmBar(onCancel: onCancel, onConfirm: {
            onConfirm(WatchEntityColors.command(kelvin: kelvin))
        }))
    }
}

#Preview {
    NavigationStack {
        WatchEntityColorTemperaturePage(
            colors: .init(presets: [], supportsWheel: false, temperature: 3200),
            range: 2000 ... 6500,
            onConfirm: { _ in },
            onCancel: {}
        )
    }
}
