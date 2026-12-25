import Alamofire
import AVFoundation
@testable import HomeAssistant
@testable import Shared
import XCTest

final class NativeAudioResourceLoaderTests: XCTestCase {
    private final class AudioProtocol: URLProtocol {
        static var handle: ((AudioProtocol, URLProtocolClient) -> Void)?

        override class func canInit(with request: URLRequest) -> Bool { true }
        override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
        override func startLoading() {
            guard let client, let handler = Self.handle else {
                XCTFail("Missing audio response handler")
                return
            }
            handler(self, client)
        }

        override func stopLoading() {}
    }

    override func tearDown() {
        AudioProtocol.handle = nil
        super.tearDown()
    }

    @MainActor
    func testMediaContextDoesNotApplyPageCredentialsToAnotherOrigin() throws {
        let origin = try XCTUnwrap(NativeAudioOrigin(url: URL(string: "https://media.example")!))
        let cookie = try XCTUnwrap(HTTPCookie(properties: [
            .name: "session", .value: "test-only", .domain: "media.example", .path: "/", .secure: "TRUE",
        ]))
        let context = NativeAudioMediaContext(server: .fake(), origin: origin, cookies: [cookie], credential: nil)

        let sameOrigin = try context.prepare(item(url: "https://media.example/song.wav"))
        XCTAssertNotNil(sameOrigin.loader)
        sameOrigin.cancel()

        let otherOrigin = try context.prepare(item(url: "https://other.example/song.wav"))
        XCTAssertNil(otherOrigin.loader)
        otherOrigin.cancel()
    }

    @MainActor
    func testMediaContextRejectsProtectedHLSAndExpiredResources() throws {
        let origin = try XCTUnwrap(NativeAudioOrigin(url: URL(string: "https://media.example")!))
        let cookie = try XCTUnwrap(HTTPCookie(properties: [
            .name: "session", .value: "test-only", .domain: "media.example", .path: "/", .secure: "TRUE",
        ]))
        let context = NativeAudioMediaContext(server: .fake(), origin: origin, cookies: [cookie], credential: nil)

        XCTAssertThrowsError(try context.prepare(item(
            url: "https://media.example/stream.m3u8", mimeType: "application/vnd.apple.mpegurl"
        ))) { error in
            XCTAssertEqual((error as? NativeAudioPlayer.Failure)?.code, "unsupported_protected_stream")
        }
        XCTAssertThrowsError(try context.prepare(item(
            url: "https://media.example/song.wav", expiresAt: Date().timeIntervalSince1970 - 1
        ))) { error in
            XCTAssertEqual((error as? NativeAudioPlayer.Failure)?.code, "resource_required")
        }
    }

    @MainActor
    func testMediaContextUsesHomeAssistantAuthenticationOnlyForServerResources() throws {
        let previousCachedApis = Current.cachedApis
        defer { Current.cachedApis = previousCachedApis }
        let server = Server.fake()
        let origin = try XCTUnwrap(NativeAudioOrigin(url: URL(string: "http://homeassistant.invalid:8123")!))
        let context = NativeAudioMediaContext(server: server, origin: origin, cookies: [], credential: nil)

        let serverMedia = try context
            .prepare(item(url: "http://homeassistant.invalid:8123/api/media/song?signature=test"))
        XCTAssertNotNil(serverMedia.loader)
        serverMedia.cancel()
        let externalMedia = try context.prepare(item(url: "https://other.example/song.wav"))
        XCTAssertNil(externalMedia.loader)
        externalMedia.cancel()
        XCTAssertThrowsError(try context.prepare(item(
            url: "http://homeassistant.invalid:8123/api/media/stream.m3u8", mimeType: "application/vnd.apple.mpegurl"
        ))) { error in
            XCTAssertEqual((error as? NativeAudioPlayer.Failure)?.code, "unsupported_protected_stream")
        }
    }

    func testRequiresConsistentRangesAndUncompressedResponses() throws {
        for (status, headers, offset) in [
            (206, ["Content-Range": "bytes 0-99/1000", "Content-Length": "100"], Int64(100)),
            (206, ["Content-Range": "bytes 100-199/*", "Content-Length": "100"], 100),
            (206, ["Content-Range": "bytes 100-199/1000", "Content-Length": "99"], 100),
            (200, ["Content-Length": "1000"], 100),
            (200, ["Content-Length": "1000", "Content-Encoding": "gzip"], 0),
        ] {
            let response = try XCTUnwrap(HTTPURLResponse(
                url: URL(string: "https://media.example/song")!, statusCode: status,
                httpVersion: nil, headerFields: headers
            ))
            XCTAssertThrowsError(try NativeAudioResourceLoader.ResponseInfo(
                response: response,
                requestedOffset: offset
            ))
        }
        let response = try XCTUnwrap(HTTPURLResponse(
            url: URL(string: "https://media.example/song")!, statusCode: 206,
            httpVersion: nil, headerFields: ["Content-Range": "bytes 100-199/1000", "Content-Length": "100"]
        ))
        let info = try NativeAudioResourceLoader.ResponseInfo(response: response, requestedOffset: 100)
        XCTAssertEqual(info.totalLength, 1000)
        XCTAssertEqual(info.length, 100)
    }

    @MainActor
    func testAVFoundationLoadsAuthenticatedAudioWithItsOriginalQuery() async throws {
        let fixture = Self.waveFile()
        let session = makeSession { stub, client in
            let request = stub.request
            XCTAssertEqual(request.url?.query, "signature=test-only")
            XCTAssertEqual(request.value(forHTTPHeaderField: "Authorization"), "Bearer test-only")
            XCTAssertEqual(request.value(forHTTPHeaderField: "Accept-Encoding"), "identity")
            let range = request.value(forHTTPHeaderField: "Range")!
                .dropFirst(6).split(separator: "-", omittingEmptySubsequences: false)
            let start = Int(range[0])!
            let end = min(Int(range[1]) ?? fixture.count - 1, fixture.count - 1)
            let response = HTTPURLResponse(
                url: request.url!, statusCode: 206, httpVersion: nil,
                headerFields: [
                    "Content-Type": "audio/wav", "Content-Length": "\(end - start + 1)",
                    "Content-Range": "bytes \(start)-\(end)/\(fixture.count)",
                ]
            )!
            client.urlProtocol(stub, didReceive: response, cacheStoragePolicy: .notAllowed)
            client.urlProtocol(stub, didLoad: fixture.subdata(in: start ..< (end + 1)))
            client.urlProtocolDidFinishLoading(stub)
        }
        let loader = try NativeAudioResourceLoader(
            url: URL(string: "https://media.example/song.wav?signature=test-only")!, session: session
        )
        defer { loader.stop() }
        let completed = expectation(description: "AVFoundation decoded a one-second audio resource")
        let task = Task { @MainActor in
            do {
                let duration = try await loader.asset.load(.duration)
                XCTAssertEqual(duration.seconds, 1, accuracy: 0.01)
            } catch {
                XCTFail("Authenticated audio failed with code \((error as NSError).code)")
            }
            completed.fulfill()
        }
        await fulfillment(of: [completed], timeout: 15)
        loader.asset.cancelLoading()
        task.cancel()
    }

    @MainActor
    func testShortValidRangesAreFetchedUntilTheLoadingRequestIsComplete() async throws {
        let fixture = Self.waveFile()
        let session = makeSession { stub, client in
            let range = stub.request.value(forHTTPHeaderField: "Range")!
                .dropFirst(6).split(separator: "-", omittingEmptySubsequences: false)
            let start = Int(range[0])!
            let requestedEnd = min(Int(range[1]) ?? fixture.count - 1, fixture.count - 1)
            let end = min(start + 2047, requestedEnd)
            let response = HTTPURLResponse(
                url: stub.request.url!, statusCode: 206, httpVersion: nil,
                headerFields: [
                    "Content-Type": "audio/wav", "Content-Length": "\(end - start + 1)",
                    "Content-Range": "bytes \(start)-\(end)/\(fixture.count)",
                ]
            )!
            client.urlProtocol(stub, didReceive: response, cacheStoragePolicy: .notAllowed)
            client.urlProtocol(stub, didLoad: fixture.subdata(in: start ..< (end + 1)))
            client.urlProtocolDidFinishLoading(stub)
        }
        let loader = try NativeAudioResourceLoader(
            url: URL(string: "https://media.example/partial.wav")!, session: session
        )
        defer { loader.stop(); loader.asset.cancelLoading() }
        let duration = try await loader.asset.load(.duration)
        XCTAssertEqual(duration.seconds, 1, accuracy: 0.01)
    }

    @MainActor
    func testServerMediaUsesItsConfiguredEndpointWithoutActiveURLRewrite() async throws {
        let previousServers = Current.servers
        let previousCachedApis = Current.cachedApis
        let servers = FakeServerManager()
        let server = servers.addFake()
        server.update { $0.connection.set(address: URL(string: "http://internal.example:8123"), for: .internal) }
        Current.servers = servers
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [AudioProtocol.self]
        let api = HomeAssistantAPI(server: server, urlConfig: configuration)
        Current.setCachedApi(api, for: server.identifier)
        defer {
            Current.cachedApis = previousCachedApis
            Current.servers = previousServers
        }
        let fixture = Self.waveFile()
        AudioProtocol.handle = { stub, client in
            XCTAssertEqual(stub.request.url?.host, "internal.example")
            XCTAssertEqual(stub.request.url?.query, "signature=test")
            XCTAssertEqual(stub.request.value(forHTTPHeaderField: "Authorization"), "Bearer FakeAccessToken")
            let range = stub.request.value(forHTTPHeaderField: "Range")!
                .dropFirst(6).split(separator: "-", omittingEmptySubsequences: false)
            let start = Int(range[0])!
            let end = min(Int(range[1]) ?? fixture.count - 1, fixture.count - 1)
            let response = HTTPURLResponse(
                url: stub.request.url!, statusCode: 206, httpVersion: nil,
                headerFields: [
                    "Content-Type": "audio/wav", "Content-Length": "\(end - start + 1)",
                    "Content-Range": "bytes \(start)-\(end)/\(fixture.count)",
                ]
            )!
            client.urlProtocol(stub, didReceive: response, cacheStoragePolicy: .notAllowed)
            client.urlProtocol(stub, didLoad: fixture.subdata(in: start ..< (end + 1)))
            client.urlProtocolDidFinishLoading(stub)
        }
        let origin = try XCTUnwrap(NativeAudioOrigin(url: URL(string: "http://homeassistant.invalid:8123")!))
        let context = NativeAudioMediaContext(server: server, origin: origin, cookies: [], credential: nil)
        let prepared = try context.prepare(item(url: "http://internal.example:8123/api/media/song.wav?signature=test"))
        defer { prepared.cancel(); prepared.item.asset.cancelLoading() }
        let duration = try await prepared.item.asset.load(.duration)
        XCTAssertEqual(duration.seconds, 1, accuracy: 0.01)
    }

    @MainActor
    func testTruncatedContinuationOfShortRangeFails() async throws {
        let fixture = Self.waveFile()
        let continued = expectation(description: "Loader requested the next byte range")
        continued.assertForOverFulfill = false
        let session = makeSession { stub, client in
            let range = stub.request.value(forHTTPHeaderField: "Range")!
                .dropFirst(6).split(separator: "-", omittingEmptySubsequences: false)
            let start = Int(range[0])!
            let requestedEnd = min(Int(range[1]) ?? fixture.count - 1, fixture.count - 1)
            let end = min(start + 2047, requestedEnd)
            let response = HTTPURLResponse(
                url: stub.request.url!, statusCode: 206, httpVersion: nil,
                headerFields: [
                    "Content-Type": "audio/wav", "Content-Length": "\(end - start + 1)",
                    "Content-Range": "bytes \(start)-\(end)/\(fixture.count)",
                ]
            )!
            client.urlProtocol(stub, didReceive: response, cacheStoragePolicy: .notAllowed)
            if start >= 2048 {
                continued.fulfill()
                client.urlProtocol(stub, didLoad: fixture.subdata(in: start ..< (start + 1)))
            } else {
                client.urlProtocol(stub, didLoad: fixture.subdata(in: start ..< (end + 1)))
            }
            client.urlProtocolDidFinishLoading(stub)
        }
        let loader = try NativeAudioResourceLoader(
            url: URL(string: "https://media.example/truncated-continuation.wav")!, session: session
        )
        defer { loader.stop(); loader.asset.cancelLoading() }
        let failed = expectation(description: "Truncated continuation is rejected")
        let task = Task {
            do {
                _ = try await loader.asset.load(.duration)
                XCTFail("Truncated audio must not be accepted")
            } catch {
                failed.fulfill()
            }
        }
        defer { task.cancel() }
        await fulfillment(of: [continued, failed], timeout: 30)
    }

    @MainActor
    func testHTTP401FinishesTheAssetAndDoesNotRetryAuthentication() async throws {
        let attempted = expectation(description: "Exactly one rejected request")
        let session = makeSession { stub, client in
            attempted.fulfill()
            let response = HTTPURLResponse(
                url: stub.request.url!, statusCode: 401, httpVersion: nil,
                headerFields: ["Content-Length": "0"]
            )!
            client.urlProtocol(stub, didReceive: response, cacheStoragePolicy: .notAllowed)
            client.urlProtocolDidFinishLoading(stub)
        }
        let loader = try NativeAudioResourceLoader(
            url: URL(string: "https://media.example/song.wav")!, session: session
        )
        defer { loader.stop() }
        let completed = expectation(description: "AVFoundation received an explicit error")
        let task = Task { @MainActor in
            do {
                _ = try await loader.asset.load(.duration)
                XCTFail("Unauthorized media must not be playable")
            } catch {
                completed.fulfill()
            }
        }
        await fulfillment(of: [attempted, completed], timeout: 15)
        loader.asset.cancelLoading()
        task.cancel()
    }

    @MainActor
    func testAuthenticatedMediaRejectsRedirectsAndNonAudioResponses() async throws {
        for (status, headers) in [
            (302, ["Location": "https://other.example/song.wav", "Content-Length": "0"]),
            (206, ["Content-Range": "bytes 0-1/2", "Content-Length": "2", "Content-Type": "text/html"]),
        ] {
            let session = makeSession { stub, client in
                XCTAssertEqual(stub.request.url?.host, "media.example")
                let response = HTTPURLResponse(
                    url: stub.request.url!, statusCode: status, httpVersion: nil, headerFields: headers
                )!
                client.urlProtocol(stub, didReceive: response, cacheStoragePolicy: .notAllowed)
                if status == 206 { client.urlProtocol(stub, didLoad: Data("no".utf8)) }
                client.urlProtocolDidFinishLoading(stub)
            }
            let loader = try NativeAudioResourceLoader(
                url: URL(string: "https://media.example/song.wav")!, session: session
            )
            let completed = expectation(description: "Invalid authenticated audio is rejected")
            let task = Task { @MainActor in
                do {
                    _ = try await loader.asset.load(.duration)
                    XCTFail("Redirects and non-audio responses must not be playable")
                } catch {
                    completed.fulfill()
                }
            }
            await fulfillment(of: [completed], timeout: 15)
            loader.stop()
            loader.asset.cancelLoading()
            task.cancel()
        }
    }

    @MainActor
    func testTruncatedAuthenticatedAudioFailsInsteadOfProducingAnAsset() async throws {
        let fixture = Self.waveFile()
        let session = makeSession { stub, client in
            guard let header = stub.request.value(forHTTPHeaderField: "Range") else {
                XCTFail("Missing audio byte range")
                return
            }
            let range = header.dropFirst(6).split(separator: "-", omittingEmptySubsequences: false)
            guard range.count == 2, let start = Int(range[0]) else {
                XCTFail("Invalid audio byte range")
                return
            }
            let end = min(Int(range[1]) ?? fixture.count - 1, fixture.count - 1)
            let response = HTTPURLResponse(
                url: stub.request.url!, statusCode: 206, httpVersion: nil,
                headerFields: [
                    "Content-Type": "audio/wav", "Content-Length": "\(end - start + 1)",
                    "Content-Range": "bytes \(start)-\(end)/\(fixture.count)",
                ]
            )!
            client.urlProtocol(stub, didReceive: response, cacheStoragePolicy: .notAllowed)
            client.urlProtocol(stub, didLoad: fixture.subdata(in: start ..< (start + 1)))
            client.urlProtocolDidFinishLoading(stub)
        }
        let loader = try NativeAudioResourceLoader(
            url: URL(string: "https://media.example/truncated.wav")!, session: session
        )
        let failed = expectation(description: "AVFoundation rejects the incomplete response")
        let task = Task { @MainActor in
            do {
                _ = try await loader.asset.load(.duration)
                XCTFail("Incomplete audio must not be accepted")
            } catch {
                failed.fulfill()
            }
        }
        defer { loader.stop(); loader.asset.cancelLoading(); task.cancel() }
        await fulfillment(of: [failed], timeout: 15)
    }

    @MainActor
    func testStoppingLoaderFailsAnInFlightAssetRequest() async throws {
        let requested = expectation(description: "Audio request started")
        let session = makeSession { _, _ in requested.fulfill() }
        let loader = try NativeAudioResourceLoader(
            url: URL(string: "https://media.example/stalled.wav")!, session: session
        )
        let cancelled = expectation(description: "The asset receives cancellation")
        let task = Task { @MainActor in
            do {
                _ = try await loader.asset.load(.duration)
                XCTFail("A stopped loader must not produce an asset")
            } catch {
                cancelled.fulfill()
            }
        }
        defer { loader.stop(); loader.asset.cancelLoading(); task.cancel() }
        await fulfillment(of: [requested], timeout: 15)
        loader.stop()
        await fulfillment(of: [cancelled], timeout: 15)
    }

    @MainActor
    func testRejectsASessionAdapterURLRewriteBeforeSendingCredentials() async throws {
        let session = makeSession(rewriteTo: URL(string: "https://other.example/song.wav")!) { _, _ in
            XCTFail("An adapted URL must be rejected before starting a network request")
        }
        let loader = try NativeAudioResourceLoader(
            url: URL(string: "https://media.example/song.wav")!, session: session
        )
        defer { loader.stop() }
        let completed = expectation(description: "AVFoundation received the adaptation error")
        let task = Task { @MainActor in
            do {
                _ = try await loader.asset.load(.duration)
                XCTFail("An adapted media origin must not be accepted")
            } catch {
                completed.fulfill()
            }
        }
        await fulfillment(of: [completed], timeout: 15)
        loader.asset.cancelLoading()
        task.cancel()
    }

    private func makeSession(
        rewriteTo: URL? = nil,
        handler: @escaping (AudioProtocol, URLProtocolClient) -> Void
    ) -> Alamofire.Session {
        AudioProtocol.handle = handler
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [AudioProtocol.self]
        let interceptor = Interceptor(adapters: [Adapter { request, _, completion in
            var request = request
            request.setValue("Bearer test-only", forHTTPHeaderField: "Authorization")
            if let rewriteTo { request.url = rewriteTo }
            completion(.success(request))
        }])
        return Alamofire.Session(configuration: configuration, interceptor: interceptor)
    }

    private func item(
        url: String, mimeType: String = "audio/wav", expiresAt: TimeInterval? = nil
    ) -> NativeAudioQueueItem {
        .init(
            id: "track", title: "Track", artist: nil, album: nil,
            resource: .init(url: URL(string: url)!, mimeType: mimeType, expiresAt: expiresAt)
        )
    }

    private static func waveFile() -> Data {
        var data = Data()
        func text(_ text: String) { data.append(contentsOf: text.utf8) }
        func integer(_ value: some FixedWidthInteger) {
            var value = value.littleEndian
            withUnsafeBytes(of: &value) { data.append(contentsOf: $0) }
        }
        text("RIFF")
        integer(UInt32(16036))
        text("WAVEfmt ")
        integer(UInt32(16))
        integer(UInt16(1))
        integer(UInt16(1))
        integer(UInt32(8000))
        integer(UInt32(16000))
        integer(UInt16(2))
        integer(UInt16(16))
        text("data")
        integer(UInt32(16000))
        data.append(Data(repeating: 0, count: 16000))
        return data
    }
}
