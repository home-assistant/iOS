import Alamofire
import AVFoundation
import Shared
import UniformTypeIdentifiers

/// Authenticated progressive audio. Public live streams and HLS use AVFoundation directly.
final class NativeAudioResourceLoader: NSObject, AVAssetResourceLoaderDelegate {
    struct ResponseInfo {
        let offset: Int64
        let length: Int64
        let totalLength: Int64
        let supportsRanges: Bool

        init(response: HTTPURLResponse, requestedOffset: Int64) throws {
            switch response.statusCode {
            case 206:
                guard let header = response.value(forHTTPHeaderField: "Content-Range"),
                      header.hasPrefix("bytes ") else {
                    throw Self.invalidResponse("Missing byte range in HTTP 206 response.")
                }
                let parts = header.dropFirst(6).split(separator: "/")
                guard parts.count == 2 else { throw Self.invalidResponse("Invalid Content-Range.") }
                let bounds = parts[0].split(separator: "-")
                guard bounds.count == 2,
                      let start = Int64(bounds[0]), let end = Int64(bounds[1]), let total = Int64(parts[1]),
                      start == requestedOffset, start >= 0, end >= start, total > end else {
                    throw Self.invalidResponse("Unexpected response byte range.")
                }
                self.offset = start
                self.length = end - start + 1
                self.totalLength = total
                self.supportsRanges = true
            case 200:
                guard requestedOffset == 0, response.expectedContentLength > 0 else {
                    throw Self.invalidResponse("The server did not honor the audio byte range.")
                }
                self.offset = 0
                self.length = response.expectedContentLength
                self.totalLength = length
                self.supportsRanges = response.value(forHTTPHeaderField: "Accept-Ranges")?.lowercased() == "bytes"
            default:
                throw NSError(domain: "NativeAudioHTTP", code: response.statusCode)
            }
            if response.expectedContentLength >= 0, response.expectedContentLength != length {
                throw Self.invalidResponse("Content-Length does not match Content-Range.")
            }
            if let encoding = response.value(forHTTPHeaderField: "Content-Encoding"),
               encoding.lowercased() != "identity" {
                throw Self.invalidResponse("Encoded audio responses cannot be mapped to byte offsets.")
            }
        }

        static func invalidResponse(_ description: String) -> NSError {
            NSError(domain: "NativeAudioStream", code: 1, userInfo: [NSLocalizedDescriptionKey: description])
        }
    }

    private final class Transfer {
        let loadingRequest: AVAssetResourceLoadingRequest
        let offset: Int64
        let end: Int64?
        var networkRequest: DataStreamRequest?
        var response: ResponseInfo?
        var received: Int64 = 0
        var responseReceived: Int64 = 0
        var totalLength: Int64?
        var contentType: String?

        init(loadingRequest: AVAssetResourceLoadingRequest) throws {
            self.loadingRequest = loadingRequest
            if let data = loadingRequest.dataRequest {
                self.offset = max(data.requestedOffset, data.currentOffset)
                let (requestedEnd, overflow) = data.requestedOffset.addingReportingOverflow(Int64(data.requestedLength))
                guard !overflow, offset >= 0, requestedEnd > offset || data.requestsAllDataToEndOfResource else {
                    throw ResponseInfo.invalidResponse("Invalid requested audio range.")
                }
                self.end = data.requestsAllDataToEndOfResource ? nil : requestedEnd
            } else {
                self.offset = 0
                self.end = 2
            }
        }
    }

    let asset: AVURLAsset
    private let url: URL
    private let session: Alamofire.Session
    private let itemID: String
    private var transfers: [ObjectIdentifier: Transfer] = [:]
    private var stopped = false

    init(url: URL, session: Alamofire.Session, itemID: String = "unknown") throws {
        guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              ["http", "https"].contains(components.scheme?.lowercased() ?? ""),
              components.host != nil, components.user == nil, components.password == nil,
              components.fragment == nil else {
            throw ResponseInfo.invalidResponse("Invalid authenticated media URL.")
        }
        components.scheme = "ha-native-audio"
        guard let assetURL = components.url else {
            throw ResponseInfo.invalidResponse("Cannot create the audio asset URL.")
        }
        self.url = url
        self.session = session
        self.itemID = itemID
        self.asset = AVURLAsset(url: assetURL)
        super.init()
        asset.resourceLoader.setDelegate(self, queue: .main)
    }

    func stop(error: Error = URLError(.cancelled)) {
        stopped = true
        let active = Array(transfers.values)
        transfers.removeAll()
        for transfer in active {
            transfer.networkRequest?.cancel()
            if !transfer.loadingRequest.isCancelled, !transfer.loadingRequest.isFinished {
                transfer.loadingRequest.finishLoading(with: error)
            }
        }
    }

    func resourceLoader(
        _ resourceLoader: AVAssetResourceLoader,
        shouldWaitForLoadingOfRequestedResource loadingRequest: AVAssetResourceLoadingRequest
    ) -> Bool {
        guard !stopped else {
            loadingRequest.finishLoading(with: URLError(.cancelled))
            return true
        }
        do {
            let transfer = try Transfer(loadingRequest: loadingRequest)
            let key = ObjectIdentifier(loadingRequest)
            transfers[key] = transfer
            start(transfer)
        } catch {
            loadingRequest.finishLoading(with: error)
        }
        return true
    }

    private func start(_ transfer: Transfer) {
        let key = ObjectIdentifier(transfer.loadingRequest)
        let offset = transfer.offset + transfer.received
        transfer.response = nil
        transfer.responseReceived = 0
        var request = URLRequest(url: url)
        request.setValue("identity", forHTTPHeaderField: "Accept-Encoding")
        let lastByte = transfer.end.map { String($0 - 1) } ?? ""
        request.setValue("bytes=\(offset)-\(lastByte)", forHTTPHeaderField: "Range")
        Current.Log.info(
            "Native audio request started: item=\(itemID), range=\(offset)-\(lastByte.isEmpty ? "end" : lastByte)"
        )
        let expectedURL = url
        let originGuard = Interceptor(adapters: [Adapter { request, _, completion in
            guard request.url == expectedURL else {
                completion(.failure(ResponseInfo.invalidResponse("The media connection changed.")))
                return
            }
            completion(.success(request))
        }])
        transfer.networkRequest = session.streamRequest(request, interceptor: originGuard)
            .redirect(using: Redirector.doNotFollow)
            .onHTTPResponse(on: .main, perform: { [weak self, weak transfer] response, completion in
                guard let self, let transfer, transfers[key] === transfer else {
                    completion(.cancel)
                    return
                }
                do {
                    guard transfer.response == nil else {
                        throw ResponseInfo.invalidResponse("Audio transfer was interrupted.")
                    }
                    Current.Log.info(
                        "Native audio response: item=\(itemID), status=\(response.statusCode), " +
                            "mime=\(response.mimeType ?? "unknown"), length=\(response.expectedContentLength), " +
                            "content_range=\(response.value(forHTTPHeaderField: "Content-Range") ?? "none")"
                    )
                    let info = try ResponseInfo(response: response, requestedOffset: offset)
                    guard let type = response.mimeType.flatMap({ UTType(mimeType: $0) }),
                          type.conforms(to: .audio) else {
                        throw ResponseInfo.invalidResponse("The server did not return progressive audio.")
                    }
                    guard transfer.totalLength == nil || transfer.totalLength == info.totalLength,
                          transfer.contentType == nil || transfer.contentType == type.identifier else {
                        throw ResponseInfo.invalidResponse("Audio changed between byte-range responses.")
                    }
                    transfer.totalLength = info.totalLength
                    transfer.contentType = type.identifier
                    transfer.response = info
                    if let content = transfer.loadingRequest.contentInformationRequest {
                        content.contentType = type.identifier
                        content.contentLength = info.totalLength
                        content.isByteRangeAccessSupported = info.supportsRanges
                    }
                    if transfer.loadingRequest.dataRequest == nil {
                        finish(transfer)
                        completion(.cancel)
                    } else {
                        completion(.allow)
                    }
                } catch {
                    finish(transfer, error: error)
                    completion(.cancel)
                }
            })
            .responseStream { [weak self, weak transfer] stream in
                guard let self, let transfer, transfers[key] === transfer else { return }
                switch stream.event {
                case let .stream(.success(data)): receive(data, for: transfer)
                case let .complete(completion): complete(transfer, error: completion.error)
                }
            }
    }

    func resourceLoader(
        _ resourceLoader: AVAssetResourceLoader,
        didCancel loadingRequest: AVAssetResourceLoadingRequest
    ) {
        let transfer = transfers.removeValue(forKey: ObjectIdentifier(loadingRequest))
        transfer?.networkRequest?.cancel()
    }

    private func receive(_ data: Data, for transfer: Transfer) {
        guard let info = transfer.response, let dataRequest = transfer.loadingRequest.dataRequest else {
            finish(transfer, error: ResponseInfo.invalidResponse("Audio arrived before response information."))
            return
        }
        guard Int64(data.count) <= info.length - transfer.responseReceived else {
            finish(transfer, error: ResponseInfo.invalidResponse("Audio exceeded its declared byte range."))
            return
        }
        transfer.responseReceived += Int64(data.count)
        let end = min(transfer.end ?? info.totalLength, info.totalLength)
        let remaining = end - transfer.offset - transfer.received
        let chunk = data.prefix(Int(min(Int64(data.count), max(0, remaining))))
        dataRequest.respond(with: chunk)
        transfer.received += Int64(chunk.count)
        if transfer.offset + transfer.received == end { finish(transfer) }
    }

    private func complete(_ transfer: Transfer, error: Error?) {
        if let error {
            finish(transfer, error: error)
            return
        }
        guard let info = transfer.response else {
            finish(transfer, error: ResponseInfo.invalidResponse("No audio response received."))
            return
        }
        guard transfer.responseReceived == info.length else {
            finish(transfer, error: ResponseInfo.invalidResponse("Audio response was truncated."))
            return
        }
        let expectedEnd = min(transfer.end ?? info.totalLength, info.totalLength)
        if transfer.offset + transfer.received < expectedEnd, info.supportsRanges {
            start(transfer)
        } else if transfer.offset + transfer.received == expectedEnd {
            finish(transfer)
        } else {
            finish(
                transfer,
                error: ResponseInfo.invalidResponse("Audio response did not complete the requested range.")
            )
        }
    }

    private func finish(_ transfer: Transfer, error: Error? = nil) {
        if let error {
            let nsError = error as NSError
            Current.Log.error(
                "Native audio transfer failed: item=\(itemID), offset=\(transfer.offset), " +
                    "received=\(transfer.received), domain=\(nsError.domain), code=\(nsError.code)"
            )
            stop(error: error)
            return
        }
        transfers.removeValue(forKey: ObjectIdentifier(transfer.loadingRequest))
        transfer.networkRequest?.cancel()
        guard !transfer.loadingRequest.isCancelled, !transfer.loadingRequest.isFinished else { return }
        transfer.loadingRequest.finishLoading()
    }
}
