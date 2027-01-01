import SFSafeSymbols
import Shared
import SwiftUI

/// The picture of a bar button: a system symbol as the system draws it, or the entity's icon.
struct WatchEntitySymbolLabel: View {
    let symbol: WatchEntitySymbol

    var body: some View {
        switch symbol {
        case let .system(symbol):
            Image(systemSymbol: symbol)
        case let .icon(icon):
            Image(uiImage: icon.image(ofSize: .init(width: 22, height: 22), color: .white))
                .renderingMode(.template)
        }
    }
}

#Preview {
    WatchEntitySymbolLabel(symbol: .icon(.doorOpenIcon))
}
