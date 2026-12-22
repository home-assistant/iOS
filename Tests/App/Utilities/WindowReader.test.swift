@testable import HomeAssistant
import Testing
import UIKit

/// The window a view is in reaches whoever asks for it, the one that only came after the view did.
@MainActor
struct WindowReaderTests {
    @Test func aNewCallbackIsToldTheWindowTheViewIsAlreadyIn() {
        let window = UIWindow(frame: .init(x: 0, y: 0, width: 100, height: 100))
        let view = WindowReader.ReaderView()
        var first: [UIWindow?] = []
        view.onWindow = { first.append($0) }
        window.addSubview(view)
        #expect(first.count == 1)
        #expect(first.first == window)

        var second: [UIWindow?] = []
        view.update { second.append($0) }

        #expect(second.count == 1)
        #expect(second.first == window)
        #expect(first.count == 1)
    }

    @Test func aViewInNoWindowTellsNothingYet() {
        let view = WindowReader.ReaderView()
        var reported: [UIWindow?] = []

        view.update { reported.append($0) }

        #expect(reported.isEmpty)
    }
}
