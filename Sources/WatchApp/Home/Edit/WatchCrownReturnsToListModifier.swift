import SwiftUI

/// Hands the crown back to the list once a row that scrolls sideways stops moving: swiping the row gives
/// it the crown, and only moving focus away and resetting it in the list's scope lands it on the list.
struct WatchCrownReturnsToListModifier: ViewModifier {
    private static let step: Duration = .milliseconds(100)
    let listFocusScope: Namespace.ID
    @Environment(\.resetFocus) private var resetFocus
    @State private var wasSwiped = false
    @State private var returns = 0
    @State private var isScrollDisabled = false
    @State private var holdsFocus = false
    @FocusState private var isHolderFocused: Bool

    func body(content: Content) -> some View {
        if #available(watchOS 11.0, *) {
            content
                .scrollDisabled(isScrollDisabled)
                .onScrollPhaseChange { _, phase in
                    if phase == .interacting {
                        wasSwiped = true
                    } else if phase == .idle, wasSwiped {
                        wasSwiped = false
                        returns += 1
                    }
                }
                .background {
                    if holdsFocus {
                        Color.clear
                            .focusable()
                            .focused($isHolderFocused)
                    }
                }
                .task(id: returns) {
                    guard returns > 0 else { return }
                    isScrollDisabled = true
                    holdsFocus = true
                    defer {
                        holdsFocus = false
                        isScrollDisabled = false
                    }
                    guard await pause() else { return }
                    isHolderFocused = true
                    guard await pause() else { return }
                    isHolderFocused = false
                    holdsFocus = false
                    guard await pause() else { return }
                    resetFocus(in: listFocusScope)
                    _ = await pause()
                }
        } else {
            content
        }
    }

    private func pause() async -> Bool {
        do {
            try await Task.sleep(for: Self.step)
            return true
        } catch {
            return false
        }
    }
}
