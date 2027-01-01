import SFSafeSymbols
import SwiftUI

/// The picture on a button: a system symbol or the entity's icon.
struct WatchEntitySymbolView: View {
    let symbol: WatchEntitySymbol
    let size: CGFloat

    var body: some View {
        switch symbol {
        case let .system(symbol):
            Image(systemSymbol: symbol).font(.system(size: size, weight: .semibold))
        case let .icon(icon):
            WatchEntityIcon(icon: icon, size: size * 1.2)
        }
    }
}

#Preview {
    HStack {
        WatchEntitySymbolView(symbol: .system(.playFill), size: 18)
        WatchEntitySymbolView(symbol: .icon(.doorOpenIcon), size: 18)
    }
}
