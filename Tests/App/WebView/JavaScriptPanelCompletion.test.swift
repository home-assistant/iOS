@testable import HomeAssistant
import Testing
import UIKit

struct JavaScriptPanelCompletionTests {
    @Test func passesTheValueItIsCalledWith() {
        var received: [Bool] = []
        let completion = JavaScriptPanelCompletion(fallback: false) { received.append($0) }

        completion(true)

        #expect(received == [true])
    }

    @Test func callsTheHandlerOnlyOnce() {
        var received: [Bool] = []
        let completion = JavaScriptPanelCompletion(fallback: false) { received.append($0) }

        completion(true)
        completion(false)
        completion.callWithFallback()

        #expect(received == [true])
    }

    @Test func callsWithTheFallbackWhenReleasedUncalled() {
        var received: [String?] = []
        _ = JavaScriptPanelCompletion<String?>(fallback: nil) { received.append($0) }

        #expect(received == [nil])
    }

    @Test func doesNotCallAgainWhenReleasedAfterBeingCalled() {
        var received: [Bool] = []
        var completion: JavaScriptPanelCompletion<Bool>? = .init(fallback: false) { received.append($0) }

        completion?(true)
        completion = nil

        #expect(received == [true])
    }

    @MainActor
    @Test func anAlertDeallocatedWithoutATapCancelsThePanel() {
        var received: [Bool] = []
        autoreleasepool {
            let alertController = UIAlertController(title: nil, message: "Sure?", preferredStyle: .alert)
            let completion = JavaScriptPanelCompletion(fallback: false) { received.append($0) }
            alertController.addAction(UIAlertAction(title: "OK", style: .default) { _ in completion(true) })
            alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completion(false) })
            #expect(received.isEmpty)
        }

        #expect(received == [false])
    }
}
