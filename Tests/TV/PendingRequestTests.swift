import Foundation
import HAKit
@testable import Shared
import Testing

/// A request the caller gave up on is never sent afterwards: HAKit keeps what it is given until there is a
/// connection, and a light would turn on long after anyone wanted it.
@MainActor
struct PendingRequestTests {
    private final class Token: HACancellable {
        var isCancelled = false
        func cancel() {
            isCancelled = true
        }
    }

    private final class Sent {
        var requests: [Token] = []
        var completions: [(Result<HAData, HAError>) -> Void] = []
    }

    private let sent = Sent()

    private func ask(timeout: Duration = .seconds(30)) -> Task<HAData, Error> {
        Task { [sent] in
            try await PendingRequest(timeout: timeout).value { completion in
                let token = Token()
                sent.requests.append(token)
                sent.completions.append(completion)
                return token
            }
        }
    }

    private func waitUntil(_ condition: () -> Bool) async {
        while !condition() {
            await Task.yield()
        }
    }

    @Test func handsBackTheAnswer() async throws {
        let request = ask()
        await waitUntil { !sent.completions.isEmpty }
        sent.completions[0](.success(.primitive("pong")))
        guard case let .primitive(value) = try await request.value else {
            Issue.record("not the answer")
            return
        }
        #expect(value as? String == "pong")
    }

    @Test func oneGivenUpOnBeforeItsTurnIsNotSent() async {
        let request = ask()
        request.cancel()
        let result = await request.result
        #expect(throws: CancellationError.self) { try result.get() }
        // Its turn on the main actor comes, and passes.
        for _ in 0 ..< 20 {
            await Task.yield()
        }
        #expect(sent.requests.filter { !$0.isCancelled }.isEmpty)
    }

    @Test func oneGivenUpOnAfterwardsIsTakenBack() async {
        let request = ask()
        await waitUntil { !sent.requests.isEmpty }
        request.cancel()
        _ = await request.result
        await waitUntil { sent.requests[0].isCancelled }
        #expect(sent.requests.count == 1)
    }

    @Test func oneThatIsNotAnsweredEnds() async {
        let result = await ask(timeout: .milliseconds(20)).result
        #expect(throws: URLError.self) { try result.get() }
        #expect(sent.requests.filter { !$0.isCancelled }.isEmpty)
    }
}
