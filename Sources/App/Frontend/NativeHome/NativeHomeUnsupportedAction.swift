import Foundation

/// Something a tap asked for that the native dashboard cannot do, to be said in an alert rather
/// than swapped for something else.
struct NativeHomeUnsupportedAction: Identifiable, Equatable {
    let id = UUID()
    let message: String
}
