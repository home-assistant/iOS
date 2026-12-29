import Foundation
@testable import Shared
import Testing
@testable import TVApp

/// What the phone is told, and what the TV shows.
@MainActor
struct TVPairingModelTests {
    private struct Transport: HAAuthTransport {
        func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
            let body = #"{"access_token":"a","refresh_token":"r","expires_in":1800,"token_type":"Bearer"}"#
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (Data(body.utf8), response)
        }
    }

    private let grant = PairingGrant(
        serverName: "Demo",
        serverURLs: [URL(string: "http://192.168.1.2:8123")!],
        authorizationCode: "code",
        clientID: "client"
    )

    private func makeModel(isServerThere: Bool = true) -> TVPairingModel {
        TVPairingModel(deviceName: "TV", signIn: ServerSignIn(transport: Transport(), probe: { _ in isServerThere }))
    }

    /// The page goes only after the answer is on its way.
    @Test func goesOnToTheHomeAfterThePhoneIsAnswered() async {
        let model = makeModel()
        var kept: [ServerInfo] = []
        await confirmation { goesOn in
            await withCheckedContinuation { (isOver: CheckedContinuation<Void, Never>) in
                Task {
                    let reply = await model.answer(grant) { info, _, _ in
                        kept.append(info)
                        return {
                            goesOn()
                            isOver.resume()
                        }
                    }
                    #expect(reply == .signedIn)
                }
            }
        }
        #expect(kept.map(\.name) == ["Demo"])
        #expect(model.failure == nil)
    }

    /// The phone must not say it worked.
    @Test func aServerThatCouldNotBeKeptIsNotSignedInTo() async {
        let model = makeModel()
        let reply = await model.answer(grant) { _, _, _ in nil }
        #expect(reply == .certificateUnusable)
        #expect(model.failure == L10n.TvApp.Pairing.certificateUnusable)
        #expect(model.state == .preparing)
    }

    @Test func aServerThatIsNotThereIsNotKept() async {
        let model = makeModel(isServerThere: false)
        var isKept = false
        let reply = await model.answer(grant) { _, _, _ in
            isKept = true
            return nil
        }
        #expect(reply == .serverUnreachable)
        #expect(!isKept)
        #expect(model.failure == L10n.TvApp.Pairing.serverUnreachable("Demo"))
    }
}
