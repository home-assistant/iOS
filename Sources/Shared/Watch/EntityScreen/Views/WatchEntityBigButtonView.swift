import SwiftUI

/// The screen that is one large button on the entity's colour.
struct WatchEntityBigButtonView: View {
    let model: WatchEntityBigButton
    let onAction: (WatchEntityAction) -> Void

    func act() {
        if let action = model.action {
            onAction(action)
        }
    }

    var body: some View {
        GeometryReader { proxy in
            let scale = WatchEntityScreenView.scale(forWidth: proxy.size.width)
            let usesDarkText = WatchEntityScreenBuilder.usesDarkText(on: model.color)
            ZStack {
                model.color
                LinearGradient(colors: [.black.opacity(0.4), .clear], startPoint: .top, endPoint: .bottom)
                    .frame(height: 64 * scale)
                    .frame(maxHeight: .infinity, alignment: .top)
                VStack(spacing: 8 * scale) {
                    Button(action: act) {
                        ZStack {
                            Circle().fill(.white)
                            if model.isRunning {
                                Circle().stroke(.white.opacity(0.4), lineWidth: 5 * scale).padding(-8 * scale)
                            }
                            WatchEntitySymbolView(symbol: model.symbol, size: 36 * scale)
                                .foregroundStyle(.black.opacity(0.8))
                        }
                        .frame(width: 88 * scale, height: 88 * scale)
                    }
                    .buttonStyle(.plain)
                    .disabled(model.action == nil)
                    .accessibilityLabel(Text(verbatim: model.title))
                    VStack(spacing: 0) {
                        Text(verbatim: model.title).font(.system(size: 19 * scale, weight: .semibold))
                        if let caption = model.caption {
                            Text(verbatim: caption).font(.system(size: 15 * scale, weight: .medium)).opacity(0.75)
                        }
                    }
                    .foregroundStyle(usesDarkText ? Color.black : Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.horizontal, 54 * scale)
                }
                .offset(y: 14 * scale)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea()
    }
}

#Preview {
    WatchEntityBigButtonView(
        model: .init(symbol: .system(.pauseFill), title: "Cleaning", caption: "Battery 80%", color: .teal),
        onAction: { _ in }
    )
    .frame(width: 208, height: 248)
}
