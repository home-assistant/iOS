import Alamofire
import AVFoundation
import Shared

@MainActor
final class NativeAudioMediaContext: NativeAudioMediaPreparing {
    struct Prepared {
        let id: String
        let resource: NativeAudioQueueItem.Resource
        let item: AVPlayerItem
        let loader: NativeAudioResourceLoader?

        func cancel() { loader?.stop() }
    }

    private final class SessionDelegate: Alamofire.SessionDelegate, @unchecked Sendable {
        let origin: NativeAudioOrigin
        let credential: URLCredential?

        init(origin: NativeAudioOrigin, credential: URLCredential?) {
            self.origin = origin
            self.credential = credential
            super.init()
        }

        override func urlSession(
            _ session: URLSession,
            task: URLSessionTask,
            didReceive challenge: URLAuthenticationChallenge,
            completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void
        ) {
            let space = challenge.protectionSpace
            if space.authenticationMethod == NSURLAuthenticationMethodClientCertificate {
                let target = NativeAudioOrigin(scheme: space.protocol ?? "https", host: space.host, port: space.port)
                guard target == origin, let credential, challenge.previousFailureCount == 0 else {
                    completionHandler(.cancelAuthenticationChallenge, nil)
                    return
                }
                completionHandler(.useCredential, credential)
                return
            }
            super.urlSession(session, task: task, didReceive: challenge, completionHandler: completionHandler)
        }
    }

    private let server: Server
    private let origin: NativeAudioOrigin
    private let cookies: [HTTPCookie]
    private let credential: URLCredential?

    init(server: Server, origin: NativeAudioOrigin, cookies: [HTTPCookie], credential: URLCredential?) {
        self.server = server
        self.origin = origin
        self.cookies = cookies
        self.credential = credential
    }

    func prepare(_ entry: NativeAudioQueueItem) throws -> Prepared {
        guard let resource = entry.resource, !resource.isExpired(at: Date()) else {
            throw NativeAudioPlayer.Failure(code: "resource_required", itemID: entry.id)
        }
        let validator = ServerOriginValidator(server: server)
        let sourceIsServer = validator.isAllowedOrigin(
            scheme: origin.url.scheme ?? "", host: origin.url.host ?? "", port: origin.url.port
        )
        let targetIsServer = validator.isAllowedOrigin(
            scheme: resource.url.scheme ?? "", host: resource.url.host ?? "", port: resource.url.port
        )
        let targetMatchesOrigin = NativeAudioOrigin(url: resource.url) == origin
        let session: Alamofire.Session?
        let route: String
        if sourceIsServer, targetIsServer {
            guard let api = Current.api(for: server) else {
                throw NativeAudioPlayer.Failure(code: "server_unavailable", itemID: entry.id)
            }
            session = api.makePinnedMediaSession()
            route = "server_resource_loader"
        } else if targetMatchesOrigin {
            let applicable = NativeAudioCookiePolicy.cookies(cookies, for: resource.url, source: origin)
            if applicable.isEmpty, credential == nil {
                session = nil
                route = "direct_same_origin_without_identity"
            } else {
                let configuration = URLSessionConfiguration.ephemeral
                configuration.urlCredentialStorage = nil
                guard let storage = configuration.httpCookieStorage else {
                    throw NativeAudioPlayer.Failure(code: "unsupported_access_context", itemID: entry.id)
                }
                storage.setCookies(applicable, for: resource.url, mainDocumentURL: origin.url)
                session = Alamofire.Session(
                    configuration: configuration,
                    delegate: SessionDelegate(origin: origin, credential: credential)
                )
                route = "webview_authenticated_resource_loader"
            }
        } else {
            // Cross-origin media never receives the calling page's cookies or identity.
            session = nil
            route = "direct_cross_origin"
        }

        Current.Log.info("Native audio media route: item=\(entry.id), route=\(route)")
        if let session {
            guard !resource.mimeType.lowercased().contains("mpegurl") else {
                throw NativeAudioPlayer.Failure(code: "unsupported_protected_stream", itemID: entry.id)
            }
            let loader = try NativeAudioResourceLoader(url: resource.url, session: session, itemID: entry.id)
            return Prepared(id: entry.id, resource: resource, item: AVPlayerItem(asset: loader.asset), loader: loader)
        }
        return Prepared(id: entry.id, resource: resource, item: AVPlayerItem(url: resource.url), loader: nil)
    }
}
