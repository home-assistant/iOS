import Foundation
import ObjectMapper
import OHHTTPStubs
import OHHTTPStubsSwift
import PromiseKit
@testable import Shared
import XCTest

class WebhookManagerTests: XCTestCase {
    private final class PassthroughBackgroundTaskRunner: HomeAssistantBackgroundTaskRunner {
        func callAsFunction<PromiseValue>(
            withName name: String,
            requiringAssertion: Bool,
            wrapping: (TimeInterval?) -> Promise<PromiseValue>
        ) -> Promise<PromiseValue> {
            wrapping(nil)
        }
    }

    private var manager: WebhookManager!
    private var api1: FakeHassAPI!
    private var api2: FakeHassAPI!
    private var webhookURL1: URL!
    private var webhookURL2: URL!
    private var previousBackgroundTask: HomeAssistantBackgroundTaskRunner!

    override func setUp() {
        super.setUp()

        previousBackgroundTask = Current.backgroundTask
        Current.backgroundTask = PassthroughBackgroundTaskRunner()

        api1 = FakeHassAPI(server: .fake())
        api2 = FakeHassAPI(server: .fake())
        webhookURL1 = api1.server.info.connection.evaluateWebhookURL()
        webhookURL2 = api2.server.info.connection.evaluateWebhookURL()

        manager = WebhookManager()
    }

    override func tearDown() {
        super.tearDown()
        HTTPStubs.removeAllStubs()

        ReplacingTestHandler.reset()

        Current.isBackgroundRequestsImmediate = { true }
        Current.backgroundTask = previousBackgroundTask
    }

    func testBackgroundHandlingCallsCompletionHandler() {
        let (didInvokePromise, didInvokeSeal) = Promise<Void>.pending()

        manager.handleBackground(for: manager.currentBackgroundSessionInfo.identifier, completionHandler: {
            didInvokeSeal.fulfill(())
        })

        sendDidFinishEvents(for: manager.currentBackgroundSessionInfo)

        XCTAssertNoThrow(try hang(didInvokePromise))
    }

    func testBackgroundHandlingCallsCompletionHandlerWhenInvokedBefore() {
        let (didInvokePromise, didInvokeSeal) = Promise<Void>.pending()

        sendDidFinishEvents(for: manager.currentBackgroundSessionInfo)

        manager.handleBackground(for: manager.currentBackgroundSessionInfo.identifier, completionHandler: {
            didInvokeSeal.fulfill(())
        })

        XCTAssertNoThrow(try hang(didInvokePromise))
    }

    func testUnbalancedBackgroundHandlingDoesntCrash() {
        // not the best test: this will crash the test execution if it fails
        sendDidFinishEvents(for: manager.currentBackgroundSessionInfo)
    }

    func testBackgroundHandlingForExtensionCallsAppropriateCompletionHandler() throws {
        let mainIdentifier = manager.currentBackgroundSessionInfo.identifier
        let testIdentifier = manager.currentBackgroundSessionInfo.identifier + "-test" + UUID().uuidString

        let (mainPromise, mainSeal) = Promise<Void>.pending()
        let (testPromise, testSeal) = Promise<Void>.pending()

        manager.handleBackground(for: mainIdentifier, completionHandler: {
            mainSeal.fulfill(())
        })

        manager.handleBackground(for: testIdentifier, completionHandler: {
            testSeal.fulfill(())
        })

        func waitRunLoop(queue: DispatchQueue = .main, count: Int = 1) {
            let expectation = expectation(description: "run loop")
            expectation.expectedFulfillmentCount = count
            for _ in 0 ..< count {
                queue.async { expectation.fulfill() }
            }
            wait(for: [expectation], timeout: 10.0)
        }

        waitRunLoop()

        XCTAssertTrue(mainPromise.isPending)
        XCTAssertTrue(testPromise.isPending)

        sendDidFinishEvents(for: manager.currentBackgroundSessionInfo)

        waitRunLoop()

        XCTAssertFalse(mainPromise.isPending)
        XCTAssertTrue(testPromise.isPending)

        sendDidFinishEvents(for: manager.sessionInfos.first(where: {
            $0.identifier == testIdentifier
        })!)

        // for the completion block
        XCTAssertNoThrow(try hang(mainPromise))
        XCTAssertNoThrow(try hang(testPromise))

        let underlyingQueue = try XCTUnwrap(manager.currentBackgroundSessionInfo.session.delegateQueue.underlyingQueue)
        // for the clearing of session infos
        waitRunLoop(
            queue: underlyingQueue,
            count: 2
        )

        // inside baseball: make sure it deallocates any references to the extension background session but not the main
        XCTAssertTrue(manager.sessionInfos.contains(where: { $0.identifier == mainIdentifier }))
        XCTAssertFalse(manager.sessionInfos.contains(where: { $0.identifier == testIdentifier }))
    }

    func testAuthenticationChallengeUnknownServer() throws {
        let task = manager.currentRegularSessionInfo.session.dataTask(
            with: URLRequest(url: URL(string: "http://example.com")!),
            completionHandler: { _, _, _ in }
        )

        let expectation = expectation(description: "completion handler")
        try manager.urlSession(
            manager.currentRegularSessionInfo.session,
            task: task,
            didReceive: SecTrust.unitTestDotExampleDotCom1.authenticationChallenge(),
            completionHandler: { disposition, credential in
                XCTAssertEqual(disposition, .performDefaultHandling)
                XCTAssertNil(credential)
                expectation.fulfill()
            }
        )

        wait(for: [expectation], timeout: 10.0)
    }

    func testSendingEphemeralFailsEntirely() {
        let expectedError = URLError(.timedOut)
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(error: expectedError)
        })

        XCTAssertThrowsError(try hang(manager.sendEphemeral(server: api1.server, request: expectedRequest))) { error in
            XCTAssertEqual((error as? URLError)?.code, expectedError.code)
        }
    }

    func testSendingEphemeralFailsOnceThenSucceeds() {
        var shouldFail = true
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)

            if shouldFail {
                shouldFail = false
                return HTTPStubsResponse(error: URLError(.notConnectedToInternet))
            } else {
                return HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: [:])
            }
        })

        XCTAssertNoThrow(try hang(manager.sendEphemeral(server: api1.server, request: expectedRequest)))
        XCTAssertFalse(shouldFail, "aka it did a loop")
    }

    func testSendingEphemeralFailsOnceThenSucceedsWithAChangedURL() {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        var nextConnectionInfo = ConnectionInfo(
            externalURL: URL(string: "http://example.changed"),
            internalURL: nil,
            cloudhookURL: nil,
            remoteUIURL: nil,
            webhookID: "given_id",
            webhookSecret: nil,
            internalSSIDs: nil,
            internalHardwareAddresses: nil,
            isLocalPushEnabled: true,
            securityExceptions: .init(),
            connectionAccessSecurityLevel: .undefined
        )

        let nextAPIWebhookURL = nextConnectionInfo.evaluateWebhookURL()
        api1.server.info.connection = nextConnectionInfo

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(error: URLError(.notConnectedToInternet))
        })

        stub(condition: { req in req.url == nextAPIWebhookURL }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: [:])
        })

        XCTAssertNoThrow(try hang(manager.sendEphemeral(server: api1.server, request: expectedRequest)))
    }

    func testSendingEphemeralFallsBackToActiveURLWhenCloudhookIsNotFound() throws {
        try assertSendingEphemeralFallsBackToActiveURL(whenCloudhookAnswers: 404)
    }

    func testSendingEphemeralFallsBackToActiveURLWhenCloudhookIsUnavailable() throws {
        try assertSendingEphemeralFallsBackToActiveURL(whenCloudhookAnswers: 503)
    }

    private func assertSendingEphemeralFallsBackToActiveURL(
        whenCloudhookAnswers statusCode: Int32,
        file: StaticString = #filePath,
        line: UInt = #line
    ) throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])
        let cloudhookURL = try XCTUnwrap(URL(string: "https://hooks.nabu.casa/cloudhook-id"))
        api1.server.info.connection.cloudhookURL = cloudhookURL
        useNetworkAwayFromHome()

        var cloudhookRequests = 0
        stub(condition: { req in req.url == cloudhookURL }, response: { _ in
            cloudhookRequests += 1
            return HTTPStubsResponse(data: Data(), statusCode: statusCode, headers: [:])
        })

        // Without the cloudhook the webhook goes to the active URL, which is where the fallback goes.
        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(data: #""result""#.data(using: .utf8)!, statusCode: 200, headers: [:])
        })

        XCTAssertEqual(
            try hang(manager.sendEphemeral(server: api1.server, request: expectedRequest)),
            "result",
            file: file,
            line: line
        )
        XCTAssertEqual(cloudhookRequests, 1, file: file, line: line)
    }

    func testSendingEphemeralKeepsCloudhookErrorWhenFallbackFails() throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])
        let cloudhookURL = try XCTUnwrap(URL(string: "https://hooks.nabu.casa/cloudhook-id"))
        api1.server.info.connection.cloudhookURL = cloudhookURL
        useNetworkAwayFromHome()

        stub(condition: { req in req.url == cloudhookURL }, response: { _ in
            HTTPStubsResponse(data: Data(), statusCode: 404, headers: [:])
        })

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { _ in
            HTTPStubsResponse(data: Data(), statusCode: 500, headers: [:])
        })

        let promise: Promise<Any> = manager.sendEphemeral(server: api1.server, request: expectedRequest)
        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? WebhookError, .unacceptableStatusCode(404))
        }
    }

    func testSendingEphemeralDoesNotFallBackForOtherCloudhookErrors() throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])
        let cloudhookURL = try XCTUnwrap(URL(string: "https://hooks.nabu.casa/cloudhook-id"))
        api1.server.info.connection.cloudhookURL = cloudhookURL
        useNetworkAwayFromHome()

        stub(condition: { req in req.url == cloudhookURL }, response: { _ in
            HTTPStubsResponse(data: Data(), statusCode: 500, headers: [:])
        })

        var activeURLRequests = 0
        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { _ in
            activeURLRequests += 1
            return HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: [:])
        })

        let promise: Promise<Any> = manager.sendEphemeral(server: api1.server, request: expectedRequest)
        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? WebhookError, .unacceptableStatusCode(500))
        }
        XCTAssertEqual(activeURLRequests, 0)
    }

    /// Off the server's home Wi-Fi, so a cloudhook is what the webhook goes to.
    private func useNetworkAwayFromHome() {
        let connectivity = Current.connectivity
        let previousCurrentNetworkState = connectivity.currentNetworkState
        let previousLastKnownNetworkState = connectivity.lastKnownNetworkState
        let previousRefreshNetworkInformation = connectivity.refreshNetworkInformation

        connectivity.currentNetworkState = { NetworkState(ssid: "Elsewhere") }
        connectivity.lastKnownNetworkState = { NetworkState(ssid: "Elsewhere") }
        connectivity.refreshNetworkInformation = {}

        addTeardownBlock {
            connectivity.currentNetworkState = previousCurrentNetworkState
            connectivity.lastKnownNetworkState = previousLastKnownNetworkState
            connectivity.refreshNetworkInformation = previousRefreshNetworkInformation
        }
    }

    func testSendingEphemeralKeepsCloudhookErrorWithoutAnActiveURL() throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])
        let cloudhookURL = try XCTUnwrap(URL(string: "https://hooks.nabu.casa/cloudhook-id"))
        api1.server.info.connection = ConnectionInfo(
            externalURL: nil,
            internalURL: nil,
            cloudhookURL: cloudhookURL,
            remoteUIURL: nil,
            webhookID: "given_id",
            webhookSecret: nil,
            internalSSIDs: nil,
            internalHardwareAddresses: nil,
            isLocalPushEnabled: false,
            securityExceptions: .init(),
            connectionAccessSecurityLevel: .undefined
        )
        useNetworkAwayFromHome()

        var cloudhookRequests = 0
        stub(condition: { req in req.url == cloudhookURL }, response: { _ in
            cloudhookRequests += 1
            return HTTPStubsResponse(data: Data(), statusCode: 404, headers: [:])
        })

        let promise: Promise<Any> = manager.sendEphemeral(server: api1.server, request: expectedRequest)
        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? WebhookError, .unacceptableStatusCode(404))
        }
        XCTAssertEqual(cloudhookRequests, 1)
    }

    func testSendingEphemeralDoesNotFallBackWhenNotSentToCloudhook() {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        var requests = 0
        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { _ in
            requests += 1
            return HTTPStubsResponse(data: Data(), statusCode: 404, headers: [:])
        })

        let promise: Promise<Any> = manager.sendEphemeral(server: api1.server, request: expectedRequest)
        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual(error as? WebhookError, .unacceptableStatusCode(404))
        }
        XCTAssertEqual(requests, 1)
    }

    func testSendingEphemeralExpectingString() throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(data: #""result""#.data(using: .utf8)!, statusCode: 200, headers: [:])
        })

        XCTAssertEqual(try hang(manager.sendEphemeral(server: api1.server, request: expectedRequest)), "result")
    }

    func testSendingEphemeralExpectingStringButGettingObject() throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(jsonObject: ["bob": "your_uncle"], statusCode: 200, headers: [:])
        })

        let promise: Promise<String> = manager.sendEphemeral(server: api1.server, request: expectedRequest)
        XCTAssertThrowsError(try hang(promise)) { error in
            switch error as? WebhookError {
            case .unexpectedType:
                break
            default:
                XCTFail("unexpected error: \(error)")
            }
        }
    }

    struct ExampleMappable: Mappable, Equatable {
        var value: String?

        init?(map: Map) {}

        init(value: String) {
            self.value = value
        }

        mutating func mapping(map: Map) {
            value <- map["value"]
        }
    }

    func testSendingEphemeralExpectingMappableObject() throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true, "etc": "yerp"])
        let expectedResponse = ExampleMappable(value: "this is a string, yeah")

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(
                jsonObject: Mapper<ExampleMappable>().toJSON(expectedResponse),
                statusCode: 200,
                headers: [:]
            )
        })

        let promise: Promise<ExampleMappable> = manager.sendEphemeral(server: api1.server, request: expectedRequest)
        XCTAssertEqual(try hang(promise), expectedResponse)
    }

    func testSendingEphemeralExpectingMappableObjectButFailing() throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true, "etc": "yerp"])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(
                data: Data(),
                statusCode: 200,
                headers: [:]
            )
        })

        let promise: Promise<ExampleMappable> = manager.sendEphemeral(server: api1.server, request: expectedRequest)
        XCTAssertThrowsError(try hang(promise)) { error in
            switch error as? WebhookError {
            case .unmappableValue:
                break
            default:
                XCTFail("unexpected error: \(error)")
            }
        }
    }

    func testSendingEphemeralExpectingMappableArray() throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true, "etc": "yerp"])
        let expectedResponse1 = ExampleMappable(value: "this is a string, yeah")
        let expectedResponse2 = ExampleMappable(value: "i to am a string")

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(
                jsonObject: Mapper<ExampleMappable>().toJSONArray([expectedResponse1, expectedResponse2]),
                statusCode: 200,
                headers: [:]
            )
        })

        let promise: Promise<[ExampleMappable]> = manager.sendEphemeral(server: api1.server, request: expectedRequest)
        XCTAssertEqual(try hang(promise), [expectedResponse1, expectedResponse2])
    }

    func testSendingEphemeralExpectingMappableArrayButFailing() throws {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true, "etc": "yerp"])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(
                data: Data(),
                statusCode: 200,
                headers: [:]
            )
        })

        let promise: Promise<[ExampleMappable]> = manager.sendEphemeral(server: api1.server, request: expectedRequest)
        XCTAssertThrowsError(try hang(promise)) { error in
            switch error as? WebhookError {
            case .unmappableValue:
                break
            default:
                XCTFail("unexpected error: \(error)")
            }
        }
    }

    func testSendEphemeralProtectionSpace() throws {
        for shouldAddException in [true, false] {
            let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])
            let networkSemaphore = DispatchSemaphore(value: 0)

            let trust = try SecTrust.unitTestDotExampleDotCom1

            if shouldAddException {
                api1.server.info.connection.securityExceptions.add(for: trust)
            } else {
                api1.server.info.connection.securityExceptions = .init()
            }

            let manager = manager!

            let stub = stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { _ in
                for session in [
                    manager.currentRegularSessionInfo.session,
                    manager.currentBackgroundSessionInfo.session,
                ] {
                    session.getAllTasks { [manager] tasks in
                        guard let task = tasks.first, tasks.count == 1 else {
                            // in the other session
                            return
                        }

                        manager.urlSession(
                            session,
                            task: task,
                            didReceive: trust.authenticationChallenge(),
                            completionHandler: { disposition, credential in
                                if shouldAddException {
                                    XCTAssertEqual(disposition, .useCredential)
                                    XCTAssertNotNil(credential)
                                    XCTAssertTrue(SecTrustEvaluateWithError(trust, nil))
                                } else {
                                    XCTAssertEqual(disposition, .rejectProtectionSpace)
                                    XCTAssertNil(credential)
                                }

                                networkSemaphore.signal()
                            }
                        )
                    }
                }

                networkSemaphore.wait()

                if shouldAddException {
                    return HTTPStubsResponse(data: #""result""#.data(using: .utf8)!, statusCode: 200, headers: [:])
                } else {
                    return HTTPStubsResponse(error: URLError(.secureConnectionFailed))
                }
            })

            if shouldAddException {
                XCTAssertEqual(try hang(manager.sendEphemeral(server: api1.server, request: expectedRequest)), "result")
            } else {
                XCTAssertThrowsError(try hang(manager.sendEphemeral(server: api1.server, request: expectedRequest)))
            }

            HTTPStubs.removeStub(stub)
        }
    }

    func testSendingTestSucceeds() throws {
        let expectedRequest = WebhookRequest(type: "get_config", data: [:])

        var newURL = URLComponents(url: webhookURL1, resolvingAgainstBaseURL: false)!
        newURL.host = "new.example.com"

        stub(condition: { req in req.url == newURL.url! }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(data: #""result""#.data(using: .utf8)!, statusCode: 200, headers: [:])
        })

        let promise = manager.sendTest(server: api1.server, baseURL: URL(string: "http://new.example.com:8123")!)
        XCTAssertNoThrow(try hang(promise))
    }

    func testSendingTestFails() throws {
        let expectedRequest = WebhookRequest(type: "get_config", data: [:])
        let expectedError = URLError(.timedOut)

        var newURL = URLComponents(url: webhookURL1, resolvingAgainstBaseURL: false)!
        newURL.host = "new.example.com"

        stub(condition: { req in req.url == newURL.url! }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(error: expectedError)
        })

        let promise = manager.sendTest(server: api1.server, baseURL: URL(string: "http://new.example.com:8123")!)

        XCTAssertThrowsError(try hang(promise)) { error in
            XCTAssertEqual((error as? URLError)?.code, expectedError.code)
        }
    }

    private func withRegistrationOfAnotherDevice(_ server: Server, _ body: () throws -> Void) rethrows {
        let prefs = Current.settingsStore.prefs
        let keys = [
            SettingsStore.integrationDeviceIDKey,
            SettingsStore.integrationDeviceIDOwnerKey,
            SettingsStore.registrationRecordsKey,
            RegistrationOwnership.earlierRegistrationsAdoptedKey,
        ]
        let previousValues = keys.map { prefs.object(forKey: $0) }
        let previousVendorID = Current.device.identifierForVendor
        let previousIsCatalyst = Current.isCatalyst
        defer {
            Current.device.identifierForVendor = previousVendorID
            Current.isCatalyst = previousIsCatalyst
            for (key, value) in zip(keys, previousValues) {
                prefs.set(value, forKey: key)
            }
        }
        Current.device.identifierForVendor = { "this-device" }
        Current.isCatalyst = false
        keys.forEach(prefs.removeObject(forKey:))
        prefs.set(true, forKey: RegistrationOwnership.earlierRegistrationsAdoptedKey)
        Current.settingsStore.setRegistrationRecord(
            RegistrationRecord(current: RegistrationIdentity(deviceID: "device-id", ownerVendorID: "other-device")),
            for: server.identifier
        )
        try body()
    }

    func testReportsAreHeldBackWhileTheRegistrationIsAnotherDevices() throws {
        try withRegistrationOfAnotherDevice(api1.server) {
            for type in ["update_location", "update_sensor_states", "register_sensor"] {
                let request = WebhookRequest(type: type, data: ["json": true])
                for promise in [
                    manager.send(server: api1.server, request: request),
                    manager.sendPassive(server: api1.server, request: request),
                ] {
                    XCTAssertThrowsError(try hang(promise), type) { error in
                        XCTAssertEqual(error as? RegistrationOwnershipError, .registeredByAnotherDevice)
                    }
                }
            }
        }
    }

    func testOtherRequestsStillGoOutWhileTheRegistrationIsAnotherDevices() throws {
        let expectedRequest = WebhookRequest(type: "call_service", data: ["json": true])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        try withRegistrationOfAnotherDevice(api1.server) {
            XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
        }
    }

    func testReportsToAServerThisDeviceRegisteredWithGoOut() throws {
        let expectedRequest = WebhookRequest(type: "update_location", data: ["json": true])

        stub(condition: { [webhookURL2] req in req.url == webhookURL2 }, response: { [api2] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api2!.server)
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        try withRegistrationOfAnotherDevice(api1.server) {
            Current.settingsStore.setRegistrationRecord(
                RegistrationRecord(current: RegistrationIdentity(deviceID: "mine", ownerVendorID: "this-device")),
                for: api2.server.identifier
            )
            XCTAssertNoThrow(try hang(manager.send(server: api2.server, request: expectedRequest)))
        }
    }

    func testSendingUnregisteredIdentifierErrors() {
        let promise1 = manager.send(
            identifier: .init(rawValue: "unregistered"),
            server: api1.server,
            request: .init(type: "test", data: ())
        )
        XCTAssertThrowsError(try hang(promise1)) { error in
            switch error as? WebhookError {
            case .unregisteredIdentifier:
                break
            default:
                XCTFail("unexpected error: \(error)")
            }
        }
    }

    func testSendingPersistentUnhandledFailsEntirely() {
        let expectedError = URLError(.timedOut)
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(error: expectedError)
        })

        XCTAssertThrowsError(try hang(manager.send(server: api1.server, request: expectedRequest))) { error in
            XCTAssertEqual((error as? URLError)?.code, expectedError.code)
        }
    }

    func testSendingPersistentUnhandledSucceeds() {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
    }

    func testSendingPersistentUnhandledSucceedsWithoutServerCache() {
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        Current.servers = with(FakeServerManager(initial: 0)) {
            _ = $0.add(identifier: api1.server.identifier, serverInfo: api1.server.info)
        }

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [self, api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            manager.serverCache.removeAll()
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
    }

    func testSendingPersistentWithExistingResolvesBothPromises() throws {
        let request1 = WebhookRequest(type: "webhook_name", data: ["json": true])
        let request2 = WebhookRequest(type: "webhook_name", data: ["elephant": true])

        let request1Expectation = expectation(description: "request1")
        let request1Blocking = expectation(description: "request1-blocking")

        let identifier = WebhookResponseIdentifier(rawValue: "replacing")
        manager.register(responseHandler: ReplacingTestHandler.self, for: identifier)

        var pendingPromise1: Promise<Void>?
        var pendingPromise2: Promise<Void>?

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            // second one, the one we want to not be cancelled
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, request2, server: api1!.server)
            return HTTPStubsResponse(jsonObject: ["result": 2], statusCode: 200, headers: nil)
        })

        var stub1: HTTPStubsDescriptor?
        stub1 = stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [manager, api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, request1, server: api1!.server)
            HTTPStubs.removeStub(stub1!)

            // first one, the one we want to cancel
            pendingPromise2 = manager!.send(identifier: identifier, server: api1!.server, request: request2)
            request1Expectation.fulfill()

            self.wait(for: [request1Blocking], timeout: 100.0)
            return HTTPStubsResponse(jsonObject: ["result": 1], statusCode: 200, headers: nil)
        })

        pendingPromise1 = manager.send(identifier: identifier, server: api1.server, request: request1)

        wait(for: [request1Expectation], timeout: 10.0)

        guard let promise1 = pendingPromise1, let promise2 = pendingPromise2 else {
            XCTFail("expected promises")
            return
        }

        XCTAssertThrowsError(try hang(promise1)) { error in
            XCTAssertEqual(error as? WebhookError, .replaced)
        }
        XCTAssertNoThrow(try hang(promise2))

        request1Blocking.fulfill()

        XCTAssertEqual(ReplacingTestHandler.createdHandlers.count, 1)
        let request = try hang(ReplacingTestHandler.createdHandlers[0].request!)
        let result = try hang(ReplacingTestHandler.createdHandlers[0].result!)

        XCTAssertEqualWebhookRequest(request, request2, server: api1.server)
        XCTAssertEqual((result as? [String: Any])?["result"] as? Int, 2)
    }

    func testLiveActivityTokenSendFencesGenerationsAndCancelsMatchingUploadsOnly() throws {
        // Even when active (`isBackgroundRequestsImmediate == true`), Live Activity tokens use the
        // regular session (10 s timeout) first so backgrounding mid-flight cannot turn them discretionary.
        Current.isBackgroundRequestsImmediate = { true }
        let previousWebhooks = Current.webhooks
        let previousGen = Current.settingsStore.prefs.object(forKey: WebhookManager.liveActivityGenerationPrefsKey)
        let dismissSpy = FakeWebhookManager()
        dismissSpy.sendEphemeralHandler = { _, _ in [:] }
        Current.webhooks = dismissSpy
        defer {
            Current.webhooks = previousWebhooks
            Current.settingsStore.prefs.set(previousGen, forKey: WebhookManager.liveActivityGenerationPrefsKey)
        }

        let matching = WebhookRequest(type: "live_activity_token", data: ["tag": "cancel-me", "push_token": "old"])
        let replacement = WebhookRequest(type: "live_activity_token", data: ["tag": "cancel-me", "push_token": "new"])
        let unrelated = WebhookRequest(type: "live_activity_token", data: ["tag": "keep-me", "push_token": "keep"])

        let matchingStarted = expectation(description: "matching-started")
        let matchingBlocking = expectation(description: "matching-blocking")
        var unrelatedPromise: Promise<Void>?
        var replacementPromise: Promise<Void>?
        var observedTimeout: TimeInterval?

        let gen1 = manager.advanceLiveActivityGeneration(forTag: "cancel-me")
        let keepGen = manager.advanceLiveActivityGeneration(forTag: "keep-me")

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { _ in
            HTTPStubsResponse(jsonObject: ["result": "ok"], statusCode: 200, headers: nil)
        })

        var stub1: HTTPStubsDescriptor?
        stub1 = stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [manager, api1] request in
            observedTimeout = request.timeoutInterval
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, matching, server: api1!.server)
            HTTPStubs.removeStub(stub1!)

            unrelatedPromise = manager!.sendLiveActivityToken(
                server: api1!.server,
                request: unrelated,
                tag: "keep-me",
                generation: keepGen,
                activityID: "activity-keep"
            )
            // Start a successor generation for the same tag/server to exercise synchronous tracked-task
            // cancellation before resume, plus `cancelLiveActivityTokenUploads` without cancelling `unrelated`.
            let gen2 = manager!.advanceLiveActivityGeneration(forTag: "cancel-me")
            replacementPromise = manager!.sendLiveActivityToken(
                server: api1!.server,
                request: replacement,
                tag: "cancel-me",
                generation: gen2,
                activityID: "activity-1"
            )
            manager!.cancelLiveActivityTokenUploads(forTag: "cancel-me", upToGeneration: gen1)
            matchingStarted.fulfill()

            self.wait(for: [matchingBlocking], timeout: 100.0)
            return HTTPStubsResponse(jsonObject: ["result": "cancelled"], statusCode: 200, headers: nil)
        })

        let matchingPromise = manager.sendLiveActivityToken(
            server: api1.server,
            request: matching,
            tag: "cancel-me",
            generation: gen1,
            activityID: "activity-1"
        )

        wait(for: [matchingStarted], timeout: 10.0)

        guard let unrelatedPromise, let replacementPromise else {
            XCTFail("expected promises")
            return
        }

        XCTAssertEqual(observedTimeout, WebhookManager.regularSessionTimeout)
        XCTAssertThrowsError(try hang(matchingPromise)) { error in
            XCTAssertEqual(error as? WebhookError, .replaced)
        }
        matchingBlocking.fulfill()
        XCTAssertNoThrow(try hang(replacementPromise))
        XCTAssertNoThrow(try hang(unrelatedPromise))

        // Generation counter persists across manager re-instantiation so restored uploads never outrank new launches.
        let relaunchedManager = WebhookManager()
        let relaunchedGen = relaunchedManager.advanceLiveActivityGeneration(forTag: "cancel-me")
        XCTAssertGreaterThan(relaunchedGen, keepGen)

        // A send started under an already-superseded or directly cancelled generation rejects with zero HTTP calls.
        HTTPStubs.removeAllStubs()
        let stubLock = NSLock()
        var unexpectedHTTPRequest = false
        stub(condition: { _ in true }, response: { _ in
            stubLock.lock()
            unexpectedHTTPRequest = true
            stubLock.unlock()
            return HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: nil)
        })
        let stalePromise = manager.sendLiveActivityToken(
            server: api1.server,
            request: matching,
            tag: "cancel-me",
            generation: gen1,
            activityID: "activity-1"
        )
        XCTAssertThrowsError(try hang(stalePromise)) { error in
            XCTAssertEqual(error as? WebhookError, .replaced)
        }
        let directCancelGen = manager.advanceLiveActivityGeneration(forTag: "cancel-direct")
        manager.cancelLiveActivityTokenUploads(forTag: "cancel-direct", upToGeneration: directCancelGen)
        let cancelledBeforeStart = manager.sendLiveActivityToken(
            server: api1.server,
            request: WebhookRequest(type: "live_activity_token", data: ["tag": "cancel-direct", "push_token": "x"]),
            tag: "cancel-direct",
            generation: directCancelGen,
            activityID: "activity-direct"
        )
        XCTAssertThrowsError(try hang(cancelledBeforeStart)) { error in
            XCTAssertEqual(error as? WebhookError, .replaced)
        }
        stubLock.lock()
        let hadUnexpectedHTTP = unexpectedHTTPRequest
        stubLock.unlock()
        XCTAssertFalse(hadUnexpectedHTTP)

        // Held-back registration ownership rejects before starting any network call.
        try withRegistrationOfAnotherDevice(api1.server) {
            let heldGen = manager.advanceLiveActivityGeneration(forTag: "held")
            let heldPromise = manager.sendLiveActivityToken(
                server: api1.server,
                request: WebhookRequest(type: "update_location", data: ["tag": "held"]),
                tag: "held",
                generation: heldGen
            )
            XCTAssertThrowsError(try hang(heldPromise)) { error in
                XCTAssertEqual(error as? RegistrationOwnershipError, .registeredByAnotherDevice)
            }
        }
    }

    func testLiveActivityTokenBypassesUnavailableCloudhookAndFallsBackToActiveURL() throws {
        let previousWebhooks = Current.webhooks
        let previousGen = Current.settingsStore.prefs.object(forKey: WebhookManager.liveActivityGenerationPrefsKey)
        let dismissSpy = FakeWebhookManager()
        let reconciledDismissExpectation: XCTestExpectation?
        #if os(iOS) && !targetEnvironment(macCatalyst)
        if #available(iOS 17.2, *) {
            reconciledDismissExpectation = expectation(description: "reconciled dismiss for cloud-bypass")
        } else {
            reconciledDismissExpectation = nil
        }
        #else
        reconciledDismissExpectation = nil
        #endif
        dismissSpy.sendEphemeralHandler = { _, request in
            if request.type == "live_activity_dismissed",
               (request.data as? [String: Any])?["tag"] as? String == "cloud-bypass" {
                reconciledDismissExpectation?.fulfill()
            }
            return [:]
        }
        Current.webhooks = dismissSpy
        defer {
            Current.webhooks = previousWebhooks
            Current.settingsStore.prefs.set(previousGen, forKey: WebhookManager.liveActivityGenerationPrefsKey)
            if let defaults = UserDefaults(suiteName: AppConstants.AppGroupID) {
                if var tags = defaults.stringArray(forKey: "liveActivityReportedTokenTags") {
                    tags.removeAll { $0 == "cloud-bypass" || $0 == "internal-cloud-bypass" }
                    defaults.set(tags, forKey: "liveActivityReportedTokenTags")
                }
                if var records = defaults.dictionary(forKey: "liveActivityReportedTokenRecords") {
                    records.removeValue(forKey: "cloud-bypass")
                    records.removeValue(forKey: "internal-cloud-bypass")
                    defaults.set(records, forKey: "liveActivityReportedTokenRecords")
                }
            }
        }

        let cloudhookURL = try XCTUnwrap(URL(string: "https://hooks.nabu.casa/la-cloudhook"))
        api1.server.info.connection.cloudhookURL = cloudhookURL
        let urls = try useInternalURLAtHome()
        useNetworkAwayFromHome()

        let request = WebhookRequest(type: "live_activity_token", data: ["tag": "cloud-bypass", "push_token": "abcd"])
        let countLock = NSLock()
        var cloudhookAttempts = 0
        var activeAttempts = 0
        var rejoinedInternalAttempts = 0
        stub(condition: { req in req.url == cloudhookURL }, response: { _ in
            countLock.lock()
            cloudhookAttempts += 1
            countLock.unlock()
            return HTTPStubsResponse(data: Data(), statusCode: 503, headers: [:])
        })
        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { _ in
            countLock.lock()
            activeAttempts += 1
            countLock.unlock()
            // Simulate joining home Wi-Fi while the external attempt times out so background fallback
            // re-evaluates endpoint selection and uses the internal URL instead of staying pinned.
            Current.connectivity.currentNetworkState = { NetworkState(ssid: "MyWifi") }
            Current.connectivity.lastKnownNetworkState = { NetworkState(ssid: "MyWifi") }
            return HTTPStubsResponse(error: URLError(.timedOut))
        })
        stub(condition: { req in req.url == urls.internal }, response: { _ in
            countLock.lock()
            rejoinedInternalAttempts += 1
            countLock.unlock()
            return HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: nil)
        })

        let gen = manager.advanceLiveActivityGeneration(forTag: "cloud-bypass")
        XCTAssertNoThrow(try hang(manager.sendLiveActivityToken(
            server: api1.server,
            request: request,
            tag: "cloud-bypass",
            generation: gen,
            activityID: "activity-cloud"
        )))
        countLock.lock()
        let firstCounts = (cloudhookAttempts, activeAttempts, rejoinedInternalAttempts)
        countLock.unlock()
        XCTAssertEqual(firstCounts.0, 1)
        XCTAssertEqual(firstCounts.1, 1)
        XCTAssertEqual(firstCounts.2, 1)
        if let reconciledDismissExpectation {
            wait(for: [reconciledDismissExpectation], timeout: 5.0)
        }

        // Internal URL unreachable -> remote cloudhook 503 -> bypasses both to external URL.
        HTTPStubs.removeAllStubs()
        _ = try useInternalURLAtHome()
        Current.connectivity.lastKnownNetworkState = { NetworkState(ssid: "MyWifi") }
        var internalAttempts = 0
        var remoteCloudAttempts = 0
        var externalAttempts = 0
        stub(condition: { req in req.url == urls.internal }, response: { _ in
            countLock.lock()
            internalAttempts += 1
            countLock.unlock()
            return HTTPStubsResponse(error: URLError(.cannotConnectToHost))
        })
        stub(condition: { req in req.url == cloudhookURL }, response: { _ in
            countLock.lock()
            remoteCloudAttempts += 1
            countLock.unlock()
            return HTTPStubsResponse(data: Data(), statusCode: 503, headers: [:])
        })
        stub(condition: { req in req.url == urls.external }, response: { _ in
            countLock.lock()
            externalAttempts += 1
            countLock.unlock()
            return HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: nil)
        })
        let internalBypassReq = WebhookRequest(
            type: "live_activity_token",
            data: ["tag": "internal-cloud-bypass", "push_token": "ef01"]
        )
        let internalGen = manager.advanceLiveActivityGeneration(forTag: "internal-cloud-bypass")
        XCTAssertNoThrow(try hang(manager.sendLiveActivityToken(
            server: api1.server,
            request: internalBypassReq,
            tag: "internal-cloud-bypass",
            generation: internalGen,
            activityID: "activity-internal-cloud"
        )))
        XCTAssertEqual(internalAttempts, 1)
        XCTAssertEqual(remoteCloudAttempts, 1)
        XCTAssertEqual(externalAttempts, 1)

        // When no active URL exists, a 404 cloudhook fails directly without retrying the dead cloudhook.
        HTTPStubs.removeAllStubs()
        useNetworkAwayFromHome()
        api1.server.info.connection = ConnectionInfo(
            externalURL: nil,
            internalURL: nil,
            cloudhookURL: cloudhookURL,
            remoteUIURL: nil,
            webhookID: "given_id",
            webhookSecret: nil,
            internalSSIDs: nil,
            internalHardwareAddresses: nil,
            isLocalPushEnabled: false,
            securityExceptions: .init(),
            connectionAccessSecurityLevel: .undefined
        )
        var noActiveCloudhookAttempts = 0
        stub(condition: { req in req.url == cloudhookURL }, response: { _ in
            countLock.lock()
            noActiveCloudhookAttempts += 1
            countLock.unlock()
            return HTTPStubsResponse(data: Data(), statusCode: 404, headers: [:])
        })
        let gen2 = manager.advanceLiveActivityGeneration(forTag: "cloud-bypass")
        XCTAssertThrowsError(try hang(manager.sendLiveActivityToken(
            server: api1.server,
            request: request,
            tag: "cloud-bypass",
            generation: gen2,
            activityID: "activity-cloud"
        ))) { error in
            XCTAssertEqual(error as? WebhookError, .unacceptableStatusCode(404))
        }
        XCTAssertEqual(noActiveCloudhookAttempts, 1)
    }

    func testSendingPersistentOnRegularSessionWithExistingDoesntCancelEphemeral() throws {
        Current.isBackgroundRequestsImmediate = { false }

        let request1 = WebhookRequest(type: "webhook_name", data: ["json": true])
        let request2 = WebhookRequest(type: "webhook_name", data: ["elephant": true])

        let request1Expectation = expectation(description: "request1")
        let request1Blocking = expectation(description: "request1-blocking")

        let identifier = WebhookResponseIdentifier(rawValue: "replacing")
        manager.register(responseHandler: ReplacingTestHandler.self, for: identifier)

        var pendingPromise1: Promise<[String: Int]>?
        var pendingPromise2: Promise<Void>?

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            // second one, the one we want to not be cancelled
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, request2, server: api1!.server)
            return HTTPStubsResponse(jsonObject: ["result": 2], statusCode: 200, headers: nil)
        })

        var stub1: HTTPStubsDescriptor?
        stub1 = stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [manager, api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, request1, server: api1!.server)
            HTTPStubs.removeStub(stub1!)

            // first one, the one we want to make sure isn't cancelled
            pendingPromise2 = manager!.send(identifier: identifier, server: api1!.server, request: request2)
            request1Expectation.fulfill()

            self.wait(for: [request1Blocking], timeout: 100.0)
            return HTTPStubsResponse(jsonObject: ["result": 1], statusCode: 200, headers: nil)
        })

        pendingPromise1 = manager.sendEphemeral(server: api1.server, request: request1)

        wait(for: [request1Expectation], timeout: 10.0)

        guard let promise1 = pendingPromise1, let promise2 = pendingPromise2 else {
            XCTFail("expected promises")
            return
        }

        XCTAssertNoThrow(try hang(promise2))
        request1Blocking.fulfill()

        XCTAssertEqual(try hang(promise1), ["result": 1])

        XCTAssertEqual(ReplacingTestHandler.createdHandlers.count, 1)
        let createdRequest = try hang(XCTUnwrap(ReplacingTestHandler.createdHandlers[0].request))
        let createdResult = try hang(XCTUnwrap(ReplacingTestHandler.createdHandlers[0].result))

        XCTAssertEqualWebhookRequest(request2, createdRequest, server: api1.server)
        XCTAssertEqual((createdResult as? [String: Any])?["result"] as? Int, 2)
    }

    func testSendingPersistentOnRegularSessionWithExistingResolvesBothPromises() throws {
        Current.isBackgroundRequestsImmediate = { false }

        let request1 = WebhookRequest(type: "webhook_name", data: ["json": true])
        let request2 = WebhookRequest(type: "webhook_name", data: ["elephant": true])

        let request1Expectation = expectation(description: "request1")
        let request1Blocking = expectation(description: "request1-blocking")

        let identifier = WebhookResponseIdentifier(rawValue: "replacing")
        manager.register(responseHandler: ReplacingTestHandler.self, for: identifier)

        var pendingPromise1: Promise<Void>?
        var pendingPromise2: Promise<Void>?

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            // second one, the one we want to not be cancelled
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, request2, server: api1!.server)
            return HTTPStubsResponse(jsonObject: ["result": 2], statusCode: 200, headers: nil)
        })

        var stub1: HTTPStubsDescriptor?
        stub1 = stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [manager, api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, request1, server: api1!.server)
            HTTPStubs.removeStub(stub1!)

            // first one, the one we want to cancel
            pendingPromise2 = manager!.send(identifier: identifier, server: api1!.server, request: request2)
            request1Expectation.fulfill()

            self.wait(for: [request1Blocking], timeout: 100.0)
            return HTTPStubsResponse(jsonObject: ["result": 1], statusCode: 200, headers: nil)
        })

        pendingPromise1 = manager.send(identifier: identifier, server: api1.server, request: request1)

        wait(for: [request1Expectation], timeout: 10.0)

        guard let promise1 = pendingPromise1, let promise2 = pendingPromise2 else {
            XCTFail("expected promises")
            return
        }

        XCTAssertThrowsError(try hang(promise1)) { error in
            XCTAssertEqual(error as? WebhookError, .replaced)
        }
        XCTAssertNoThrow(try hang(promise2))

        request1Blocking.fulfill()

        XCTAssertEqual(ReplacingTestHandler.createdHandlers.count, 1)
        let request = try hang(ReplacingTestHandler.createdHandlers[0].request!)
        let result = try hang(ReplacingTestHandler.createdHandlers[0].result!)

        XCTAssertEqualWebhookRequest(request, request2, server: api1.server)
        XCTAssertEqual((result as? [String: Any])?["result"] as? Int, 2)
    }

    func testSendingPersistentWithExistingCallsButNotReplacing() throws {
        let request1 = WebhookRequest(type: "webhook_name", data: ["json": true])
        let request2 = WebhookRequest(type: "webhook_name", data: ["elephant": true])

        let request1Expectation = expectation(description: "request1")
        let request1Blocking = expectation(description: "request1-blocking")

        let identifier = WebhookResponseIdentifier(rawValue: "replacing")
        manager.register(responseHandler: ReplacingTestHandler.self, for: identifier)
        ReplacingTestHandler.shouldReplace = false

        var pendingPromise1: Promise<Void>?
        var pendingPromise2: Promise<Void>?

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, request2, server: api1!.server)
            DispatchQueue.main.async { request1Blocking.fulfill() }
            return HTTPStubsResponse(jsonObject: ["result": 2], statusCode: 200, headers: nil)
        })

        var stub1: HTTPStubsDescriptor?
        stub1 = stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [manager, api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, request1, server: api1!.server)
            HTTPStubs.removeStub(stub1!)

            pendingPromise2 = manager!.send(identifier: identifier, server: api1!.server, request: request2)
            request1Expectation.fulfill()

            self.wait(for: [request1Blocking], timeout: 100.0)
            return HTTPStubsResponse(jsonObject: ["result": 1], statusCode: 200, headers: nil)
        })

        pendingPromise1 = manager.send(identifier: identifier, server: api1.server, request: request1)

        wait(for: [request1Expectation], timeout: 10.0)

        guard let promise1 = pendingPromise1, let promise2 = pendingPromise2 else {
            XCTFail("expected promises")
            return
        }

        XCTAssertNoThrow(try hang(promise1))
        XCTAssertNoThrow(try hang(promise2))

        // stubs are handling whether the content was called
        XCTAssertEqual(ReplacingTestHandler.createdHandlers.count, 2)
    }

    func testSendPersistentDifferentIdentifiersDontInteract() {
        let identifier = WebhookResponseIdentifier(rawValue: "replacing")
        manager.register(responseHandler: ReplacingTestHandler.self, for: identifier)

        let request1 = WebhookRequest(type: "webhook_name", data: ["json": true])
        let request2 = WebhookRequest(type: "webhook_name", data: ["elephant": true])

        let networkSemaphore = DispatchSemaphore(value: 0)

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { _ in
            networkSemaphore.wait()
            return HTTPStubsResponse(jsonObject: ["result": true], statusCode: 200, headers: nil)
        })

        let promise1 = manager.send(identifier: .unhandled, server: api1.server, request: request1)
        let promise2 = manager.send(identifier: identifier, server: api1.server, request: request2)

        networkSemaphore.signal()
        networkSemaphore.signal()

        XCTAssertNoThrow(try hang(promise1))
        XCTAssertNoThrow(try hang(promise2))

        XCTAssertTrue(ReplacingTestHandler.shouldReplaceInvocations.isEmpty)
    }

    func testSendPersistentWhenBackgroundRequestsForcedDiscretionarySucceeds() {
        Current.isBackgroundRequestsImmediate = { false }

        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
    }

    func testSendPersistentWhenBackgroundRequestsForcedDiscretionaryFailsInitially() {
        Current.isBackgroundRequestsImmediate = { false }

        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        var hasFailed = false

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)

            if !hasFailed {
                hasFailed = true
                return HTTPStubsResponse(error: URLError(.timedOut))
            } else {
                return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
            }
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
    }

    func testSendPersistentWhenBackgroundRequestsForcedDiscretionaryFailsEverything() {
        Current.isBackgroundRequestsImmediate = { false }

        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        var hasFailed = false

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] request in
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)

            if !hasFailed {
                hasFailed = true
                return HTTPStubsResponse(error: URLError(.timedOut))
            } else {
                return HTTPStubsResponse(error: URLError(.dnsLookupFailed))
            }
        })

        XCTAssertThrowsError(try hang(manager.send(server: api1.server, request: expectedRequest))) { error in
            XCTAssertEqual((error as? URLError)?.code, .dnsLookupFailed)
        }
    }

    func testSendPersistentInBackgroundFailsOverBeforeBackgroundTimeRunsOut() {
        Current.isBackgroundRequestsImmediate = { false }

        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        var timeouts = [TimeInterval]()
        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { request in
            timeouts.append(request.timeoutInterval)
            if timeouts.count == 1 {
                return HTTPStubsResponse(error: URLError(.timedOut))
            } else {
                return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
            }
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
        XCTAssertEqual(timeouts.count, 2)
        XCTAssertEqual(timeouts.first, WebhookManager.regularSessionTimeout)
        XCTAssertNotEqual(timeouts.last, WebhookManager.regularSessionTimeout)
    }

    func testSendPersistentInForegroundKeepsDefaultTimeout() {
        Current.isBackgroundRequestsImmediate = { true }

        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        var timeouts = [TimeInterval]()
        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { request in
            timeouts.append(request.timeoutInterval)
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
        XCTAssertEqual(timeouts.count, 1)
        XCTAssertNotEqual(timeouts.first, WebhookManager.regularSessionTimeout)
    }

    func testSendPersistentRetriesRemoteURLWhenInternalURLIsUnreachable() throws {
        Current.isBackgroundRequestsImmediate = { false }
        let urls = try useInternalURLAtHome()
        let expectedRequest = WebhookRequest(type: "update_location", data: ["json": true])

        var internalRequests = 0
        stub(condition: { req in req.url == urls.internal }, response: { _ in
            internalRequests += 1
            return HTTPStubsResponse(error: URLError(.cannotConnectToHost))
        })

        var externalRequests = 0
        stub(condition: { req in req.url == urls.external }, response: { [api1] request in
            externalRequests += 1
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
        XCTAssertEqual(internalRequests, 1)
        XCTAssertEqual(externalRequests, 1)
        XCTAssertNil(Current.connectivity.lastKnownNetworkState().ssid)
    }

    func testSendPersistentRetriesCloudhookWhenInternalURLIsUnreachable() throws {
        Current.isBackgroundRequestsImmediate = { false }
        let urls = try useInternalURLAtHome()
        let cloudhookURL = try XCTUnwrap(URL(string: "https://hooks.nabu.casa/cloudhook-id"))
        api1.server.info.connection.cloudhookURL = cloudhookURL
        let expectedRequest = WebhookRequest(type: "update_location", data: ["json": true])

        stub(condition: { req in req.url == urls.internal }, response: { _ in
            HTTPStubsResponse(error: URLError(.notConnectedToInternet))
        })

        var externalRequests = 0
        stub(condition: { req in req.url == urls.external }, response: { _ in
            externalRequests += 1
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        var cloudhookRequests = 0
        stub(condition: { req in req.url == cloudhookURL }, response: { [api1] request in
            cloudhookRequests += 1
            XCTAssertEqualWebhookRequest(request.ohhttpStubs_httpBody, expectedRequest, server: api1!.server)
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
        XCTAssertEqual(cloudhookRequests, 1)
        XCTAssertEqual(externalRequests, 0)
    }

    func testSendPersistentUsesBackgroundSessionWhenRemoteURLFailsToo() throws {
        Current.isBackgroundRequestsImmediate = { false }
        let urls = try useInternalURLAtHome()
        let expectedRequest = WebhookRequest(type: "update_location", data: ["json": true])

        var internalRequests = 0
        stub(condition: { req in req.url == urls.internal }, response: { _ in
            internalRequests += 1
            if internalRequests == 1 {
                return HTTPStubsResponse(error: URLError(.cannotConnectToHost))
            } else {
                return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
            }
        })

        var externalRequests = 0
        stub(condition: { req in req.url == urls.external }, response: { _ in
            externalRequests += 1
            return HTTPStubsResponse(error: URLError(.timedOut))
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
        XCTAssertEqual(internalRequests, 2)
        XCTAssertEqual(externalRequests, 1)
        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "MyWifi")
    }

    func testSendPersistentBackgroundFallbackUsesNetworkJoinedDuringAttempts() throws {
        Current.isBackgroundRequestsImmediate = { false }
        let urls = try useInternalURLAtHome()
        let expectedRequest = WebhookRequest(type: "update_location", data: ["json": true])

        var internalRequests = 0
        stub(condition: { req in req.url == urls.internal }, response: { _ in
            internalRequests += 1
            return HTTPStubsResponse(error: URLError(.cannotConnectToHost))
        })

        var externalRequests = 0
        stub(condition: { req in req.url == urls.external }, response: { _ in
            externalRequests += 1
            if externalRequests == 1 {
                Current.connectivity.updateLastKnownNetworkState(NetworkState(ssid: "Elsewhere"))
                return HTTPStubsResponse(error: URLError(.timedOut))
            } else {
                return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
            }
        })

        XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
        XCTAssertEqual(internalRequests, 1)
        XCTAssertEqual(externalRequests, 2)
    }

    func testSendPersistentDoesNotRetryRemoteURLWhenInternalURLAnswers() throws {
        Current.isBackgroundRequestsImmediate = { false }
        let urls = try useInternalURLAtHome()
        let expectedRequest = WebhookRequest(type: "update_location", data: ["json": true])

        stub(condition: { req in req.url == urls.internal }, response: { _ in
            HTTPStubsResponse(jsonObject: [:], statusCode: 500, headers: nil)
        })

        var externalRequests = 0
        stub(condition: { req in req.url == urls.external }, response: { _ in
            externalRequests += 1
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        XCTAssertThrowsError(try hang(manager.send(server: api1.server, request: expectedRequest))) { error in
            XCTAssertEqual(error as? WebhookError, .unacceptableStatusCode(500))
        }
        XCTAssertEqual(externalRequests, 0)
        XCTAssertEqual(Current.connectivity.lastKnownNetworkState().ssid, "MyWifi")
    }

    func testSendPersistentDoesNotRetryRemoteURLWhenInternalURLWasNotUsed() throws {
        Current.isBackgroundRequestsImmediate = { false }
        let urls = try useInternalURLAtHome()
        useNetworkAwayFromHome()
        let expectedRequest = WebhookRequest(type: "update_location", data: ["json": true])

        var internalRequests = 0
        stub(condition: { req in req.url == urls.internal }, response: { _ in
            internalRequests += 1
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        var externalRequests = 0
        stub(condition: { req in req.url == urls.external }, response: { _ in
            externalRequests += 1
            return HTTPStubsResponse(error: URLError(.cannotConnectToHost))
        })

        XCTAssertThrowsError(try hang(manager.send(server: api1.server, request: expectedRequest))) { error in
            XCTAssertEqual((error as? URLError)?.code, .cannotConnectToHost)
        }
        XCTAssertEqual(externalRequests, 2)
        XCTAssertEqual(internalRequests, 0)
    }

    func testSendPersistentInBackgroundDoesNotRetryAfterAPIError() {
        Current.isBackgroundRequestsImmediate = { false }
        let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])

        var requests = 0
        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { [api1] _ in
            requests += 1
            api1!.server.info.connection.set(address: nil, for: .external)
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        XCTAssertThrowsError(try hang(manager.send(server: api1.server, request: expectedRequest))) { error in
            guard case HomeAssistantAPI.APIError.noAPIAvailable = error else {
                return XCTFail("unexpected error \(error)")
            }
        }
        XCTAssertEqual(requests, 1)
    }

    func testSendPersistentDoesNotFallBackAfterAPIErrorFromRemoteURL() throws {
        Current.isBackgroundRequestsImmediate = { false }
        let urls = try useInternalURLAtHome()
        let expectedRequest = WebhookRequest(type: "update_location", data: ["json": true])

        var internalRequests = 0
        stub(condition: { req in req.url == urls.internal }, response: { _ in
            internalRequests += 1
            return HTTPStubsResponse(error: URLError(.cannotConnectToHost))
        })

        var externalRequests = 0
        stub(condition: { req in req.url == urls.external }, response: { [api1] _ in
            externalRequests += 1
            api1!.server.info.connection.set(address: nil, for: .internal)
            api1!.server.info.connection.set(address: nil, for: .external)
            return HTTPStubsResponse(jsonObject: ["hello": "goodbye"], statusCode: 200, headers: nil)
        })

        XCTAssertThrowsError(try hang(manager.send(server: api1.server, request: expectedRequest))) { error in
            guard case HomeAssistantAPI.APIError.noAPIAvailable = error else {
                return XCTFail("unexpected error \(error)")
            }
        }
        XCTAssertEqual(internalRequests, 1)
        XCTAssertEqual(externalRequests, 1)
    }

    func testRemoteWebhookURLUsesRemoteUIWhenCloudIsEnabled() throws {
        let urls = try useInternalURLAtHome()
        let remoteUIURL = try XCTUnwrap(URL(string: "https://example.ui.nabu.casa"))
        api1.server.info.connection.set(address: remoteUIURL, for: .remoteUI)
        api1.server.info.connection.useCloud = true

        XCTAssertEqual(WebhookManager.remoteWebhookURL(
            for: api1.server,
            unreachableInternalURL: urls.internal,
            error: URLError(.cannotConnectToHost)
        ), remoteUIURL.appendingPathComponent(api1.server.info.connection.webhookPath, isDirectory: false))
    }

    func testRemoteWebhookURLIsNilWhenRemoteURLIsTheInternalURL() throws {
        let urls = try useInternalURLAtHome()
        let internalBaseURL = try XCTUnwrap(api1.server.info.connection.address(for: .internal))
        api1.server.info.connection.set(address: internalBaseURL, for: .external)

        XCTAssertNil(WebhookManager.remoteWebhookURL(
            for: api1.server,
            unreachableInternalURL: urls.internal,
            error: URLError(.cannotConnectToHost)
        ))
    }

    func testRemoteWebhookURLIgnoresErrorsThatAreNotTransportFailures() throws {
        let urls = try useInternalURLAtHome()

        XCTAssertNil(WebhookManager.remoteWebhookURL(
            for: api1.server,
            unreachableInternalURL: urls.internal,
            error: WebhookError.unacceptableStatusCode(500)
        ))
        XCTAssertNil(WebhookManager.remoteWebhookURL(
            for: api1.server,
            unreachableInternalURL: urls.internal,
            error: URLError(.cancelled)
        ))
        XCTAssertEqual(WebhookManager.remoteWebhookURL(
            for: api1.server,
            unreachableInternalURL: urls.internal,
            error: URLError(.dnsLookupFailed)
        ), urls.external)
    }

    private func useInternalURLAtHome() throws -> (internal: URL, external: URL) {
        let internalBaseURL = try XCTUnwrap(URL(string: "http://192.168.1.2:8123"))
        api1.server.info.connection.set(address: internalBaseURL, for: .internal)

        let connectivity = Current.connectivity
        let previousCurrentNetworkState = connectivity.currentNetworkState
        let previousRefreshNetworkInformation = connectivity.refreshNetworkInformation

        connectivity.currentNetworkState = { NetworkState(ssid: "MyWifi") }
        connectivity.refreshNetworkInformation = {}
        connectivity.updateLastKnownNetworkState(NetworkState(ssid: "MyWifi"))

        addTeardownBlock {
            connectivity.currentNetworkState = previousCurrentNetworkState
            connectivity.refreshNetworkInformation = previousRefreshNetworkInformation
            connectivity.updateLastKnownNetworkState(NetworkState())
        }

        let webhookPath = api1.server.info.connection.webhookPath
        let externalBaseURL = try XCTUnwrap(api1.server.info.connection.address(for: .external))
        return (
            internal: internalBaseURL.appendingPathComponent(webhookPath, isDirectory: false),
            external: externalBaseURL.appendingPathComponent(webhookPath, isDirectory: false)
        )
    }

    func testSendPersistentPassively() throws {
        let request = WebhookRequest(type: "webhook_name", data: ["json": true])

        let networkExpectation = expectation(description: "network was invoked")
        let networkSemaphore = DispatchSemaphore(value: 0)

        stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { _ in
            networkSemaphore.wait()
            networkExpectation.fulfill()
            return HTTPStubsResponse(jsonObject: ["result": true], statusCode: 200, headers: nil)
        })

        let promise = manager.sendPassive(identifier: .unhandled, server: api1.server, request: request)

        // it should be complete before the network call completes, so wait for its signal before finishing the network
        XCTAssertNoThrow(try hang(promise))

        // clean up the semaphore we're using to block the network
        networkSemaphore.signal()

        // but we do want to make sure the network call actually took place
        wait(for: [networkExpectation], timeout: 10.0)
    }

    func testSendingPassivelyToAServerWithoutAURLFails() throws {
        let server = Server.fake { info in
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .internal)
            info.connection.cloudhookURL = nil
        }
        var reachedTheNetwork = false
        stub(condition: { _ in true }, response: { _ in
            reachedTheNetwork = true
            return HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: nil)
        })

        // Without a URL nothing is sent, and without an API there is nothing to handle the failure.
        XCTAssertThrowsError(try hang(manager.sendPassive(
            server: server,
            request: WebhookRequest(type: "webhook_name", data: ["json": true])
        ))) { error in
            XCTAssertEqual(error as? HomeAssistantAPI.APIError, .noAPIAvailable)
        }
        XCTAssertFalse(reachedTheNetwork)
    }

    func testSendPersistentProtectionSpace() throws {
        // we want to fail through both regular & background, when failing
        Current.isBackgroundRequestsImmediate = { false }

        for shouldAddException in [true, false] {
            let expectedRequest = WebhookRequest(type: "webhook_name", data: ["json": true])
            let networkSemaphore = DispatchSemaphore(value: 0)

            let trust = try SecTrust.unitTestDotExampleDotCom1

            if shouldAddException {
                api1.server.info.connection.securityExceptions.add(for: trust)
            } else {
                api1.server.info.connection.securityExceptions = .init()
            }

            let manager = manager!

            let stub = stub(condition: { [webhookURL1] req in req.url == webhookURL1 }, response: { _ in
                for session in [
                    manager.currentRegularSessionInfo.session,
                    manager.currentBackgroundSessionInfo.session,
                ] {
                    session.getAllTasks { [manager] tasks in
                        guard let task = tasks.first, tasks.count == 1 else {
                            // in the other session
                            return
                        }

                        manager.urlSession(
                            session,
                            task: task,
                            didReceive: trust.authenticationChallenge(),
                            completionHandler: { disposition, credential in
                                if shouldAddException {
                                    XCTAssertEqual(disposition, .useCredential)
                                    XCTAssertNotNil(credential)
                                    XCTAssertTrue(SecTrustEvaluateWithError(trust, nil))
                                } else {
                                    XCTAssertEqual(disposition, .rejectProtectionSpace)
                                    XCTAssertNil(credential)
                                }

                                networkSemaphore.signal()
                            }
                        )
                    }
                }

                networkSemaphore.wait()

                if shouldAddException {
                    return HTTPStubsResponse(jsonObject: [:], statusCode: 200, headers: nil)
                } else {
                    return HTTPStubsResponse(error: URLError(.secureConnectionFailed))
                }
            })

            if shouldAddException {
                XCTAssertNoThrow(try hang(manager.send(server: api1.server, request: expectedRequest)))
            } else {
                XCTAssertThrowsError(try hang(manager.send(server: api1.server, request: expectedRequest)))
            }

            HTTPStubs.removeStub(stub)
        }
    }

    private func sendDidFinishEvents(for sessionInfo: WebhookSessionInfo) {
        sessionInfo.session.delegateQueue.addOperation {
            sessionInfo.session.delegate?.urlSessionDidFinishEvents?(forBackgroundURLSession: sessionInfo.session)
        }
        sessionInfo.session.delegateQueue.waitUntilAllOperationsAreFinished()
    }
}

private func XCTAssertEqualWebhookRequest(
    _ lhsData: Data?,
    _ rhs: WebhookRequest,
    server: Server,
    file: StaticString = #filePath,
    line: UInt = #line
) {
    do {
        let mapper = Mapper<WebhookRequest>(context: WebhookRequestContext.server(server))
        let lhs = try mapper.map(JSONObject: JSONSerialization.jsonObject(with: lhsData ?? Data()))
        XCTAssertEqualWebhookRequest(lhs, rhs, server: server, file: file, line: line)
    } catch {
        XCTFail("got error: \(error)", file: file, line: line)
    }
}

private func XCTAssertEqualWebhookRequest(
    _ lhs: WebhookRequest,
    _ rhs: WebhookRequest,
    server: Server,
    file: StaticString = #filePath,
    line: UInt = #line
) {
    let mapper = Mapper<WebhookRequest>(context: WebhookRequestContext.server(server))

    func value(for request: WebhookRequest) throws -> String {
        var writeOptions: JSONSerialization.WritingOptions = [.prettyPrinted]

        if #available(iOS 11, *) {
            writeOptions.insert(.sortedKeys)
        }

        let json = mapper.toJSON(request)
        let data = try JSONSerialization.data(withJSONObject: json, options: writeOptions)
        return String(data: data, encoding: .utf8) ?? ""
    }

    XCTAssertEqual(try value(for: lhs), try value(for: rhs), file: file, line: line)
}

private class FakeHassAPI: HomeAssistantAPI {}

class ReplacingTestHandler: WebhookResponseHandler {
    static var returnedResult: WebhookResponseHandlerResult?
    static var shouldReplace: Bool = true

    static func reset() {
        returnedResult = nil
        shouldReplace = true
        createdHandlers = []
        shouldReplaceInvocations = []
    }

    static var createdHandlers = [ReplacingTestHandler]()
    required init(api: HomeAssistantAPI) {
        Self.createdHandlers.append(self)
    }

    static var shouldReplaceInvocations = [(current: WebhookRequest, proposed: WebhookRequest)]()

    static func shouldReplace(
        request current: WebhookRequest,
        with proposed: WebhookRequest
    ) -> Bool {
        shouldReplaceInvocations.append((current, proposed))
        return shouldReplace
    }

    var request: Promise<WebhookRequest>?
    var result: Promise<Any>?

    func handle(
        request: Promise<WebhookRequest>,
        result: Promise<Any>
    ) -> Guarantee<WebhookResponseHandlerResult> {
        self.request = request
        self.result = result
        return .value(Self.returnedResult ?? .default)
    }
}
