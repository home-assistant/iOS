import Foundation
@testable import HomeAssistant

final class FakeCameraLiveBridge: CarPlayCameraLiveBridging {
    var onFailure: ((Error) -> Void)?
    var result: Result<URL, Error> = .success(URL(string: "http://127.0.0.1:9/token/live.m3u8")!)
    /// Runs while the player waits for the address.
    var whileStarting: (() async -> Void)?
    private(set) var stopCount = 0

    func start() async throws -> URL {
        await whileStarting?()
        return try result.get()
    }

    func stop() {
        stopCount += 1
    }
}
