import SwiftUI

/// A screen's corner buttons, drawn over it. The system's bars place them on watchOS 10 and later;
/// before that there is no bottom bar, so the screen draws its own in the same places.
struct WatchEntityCornerButtons: View {
    let screen: WatchEntityScreen
    let onAction: (WatchEntityAction) -> Void

    var body: some View {
        VStack {
            HStack {
                Spacer()
                corner(screen.top)
            }
            Spacer()
            HStack {
                corner(screen.leading)
                Spacer()
                corner(screen.center)
                Spacer()
                corner(screen.trailing)
            }
        }
        .padding(.horizontal, 14)
        .padding(.top, 20)
        .padding(.bottom, 16)
    }

    @ViewBuilder
    private func corner(_ button: WatchEntityButton?) -> some View {
        if let button {
            WatchEntityCornerButton(button: button, onAction: onAction)
        } else {
            Color.clear.frame(width: 36, height: 36)
        }
    }
}

#Preview {
    WatchEntityCornerButtons(
        screen: .init(
            content: .fill(.init(value: "21")),
            top: .init(symbol: .system(.ellipsis), title: "More", action: .refresh),
            leading: .init(symbol: .system(.minus), title: "Lower", action: .refresh),
            trailing: .init(symbol: .system(.plus), title: "Raise", action: .refresh)
        ),
        onAction: { _ in }
    )
    .frame(width: 208, height: 248)
    .background(.orange)
}
