import Foundation
import SFSafeSymbols

/// The picture on a button: a system symbol for what the system has one for, or the entity's icon.
public enum WatchEntitySymbol: Equatable {
    case system(SFSymbol)
    case icon(MaterialDesignIcons)
}
