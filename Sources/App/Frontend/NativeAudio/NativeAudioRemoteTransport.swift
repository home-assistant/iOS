import Foundation

@MainActor
protocol NativeAudioRemoteTransport: AnyObject {
    var isAuthorized: Bool { get }
    func serverBaseURL() async -> URL?
    func connect(sessionID: String, receive: @escaping ([String: Any]) -> Void) async throws
    func send(type: String, payload: [String: Any]) async throws
    func close()
}
