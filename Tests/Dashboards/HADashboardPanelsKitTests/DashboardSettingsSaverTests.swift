@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

// swiftformat:disable hoistAwait hoistTry

/// The saves of a page whose changes are saved as they are made: one at a time, the latest last.
@MainActor
struct DashboardSettingsSaverTests {
    @Test
    func nothingNeedsSavingUntilSomethingIsRead() {
        let saver = DashboardSettingsSaver<Int>()
        #expect(!saver.needsSaving(1))
        saver.read(1)
        #expect(!saver.needsSaving(1))
        #expect(saver.needsSaving(2))
    }

    @Test
    func aChangeTakenBackWhileItIsSavedIsSavedToo() async throws {
        let server = SlowSaveServer<Int>()
        let saver = DashboardSettingsSaver<Int>()
        saver.read(1)

        save(2, saver, server)
        try await server.waitForRequest()
        // The first save is on its way: what the server held before is a change again.
        #expect(saver.needsSaving(1))
        save(1, saver, server)
        #expect(server.received == [2])

        server.answer()
        try await server.waitForRequest()
        #expect(server.received == [2, 1])
        #expect(saver.saved == 2)
        server.answer()
        try await settled(saver, at: 1)
        #expect(server.received == [2, 1])
    }

    @Test
    func onlyTheLatestOfTheChangesMadeMeanwhileIsSaved() async throws {
        let server = SlowSaveServer<Int>()
        let saver = DashboardSettingsSaver<Int>()
        saver.read(1)

        save(2, saver, server)
        try await server.waitForRequest()
        save(3, saver, server)
        save(4, saver, server)
        server.answer()
        try await server.waitForRequest()
        server.answer()
        try await settled(saver, at: 4)
        #expect(server.received == [2, 4])
    }

    @Test
    func aRefusalIsSaidWithWhatWasRefused() async throws {
        let server = SlowSaveServer<Int>()
        let saver = DashboardSettingsSaver<Int>()
        saver.read(1)
        var refused: [Int] = []

        save(2, saver, server) { refused.append($0) }
        try await server.waitForRequest()
        server.answer(.failure(SystemPagesServerError(code: "refused")))
        try await settled(saver, at: 1)
        #expect(refused == [2])
        #expect(saver.saved == 1)
    }

    /// The server may have kept what it failed to answer, so what it held before is sent again.
    @Test
    func aChangeTakenBackIsSentAfterAFailureToo() async throws {
        let server = SlowSaveServer<Int>()
        let saver = DashboardSettingsSaver<Int>()
        saver.read(1)
        var refused: [Int] = []

        save(2, saver, server) { refused.append($0) }
        try await server.waitForRequest()
        save(1, saver, server) { refused.append($0) }
        server.answer(.failure(SystemPagesServerError(code: "timeout")))
        try await server.waitForRequest()
        server.answer()
        try await settled(saver, at: 1)
        #expect(server.received == [2, 1])
        #expect(refused.isEmpty)
    }

    /// A choice that is none, as a location that follows the settings.
    @Test
    func noValueIsAChoiceToo() async throws {
        let server = SlowSaveServer<Int?>()
        let saver = DashboardSettingsSaver<Int?>()
        saver.read(3)
        #expect(saver.needsSaving(nil))
        saver.save(nil, send: server.save) { _, _ in }
        try await server.waitForRequest()
        server.answer()
        try await SlowSaveServer<Int?>.wait(until: { !saver.needsSaving(nil) }, "The choice was not saved")
        #expect(server.received == [nil])
    }

    /// A slow save of an earlier step reaches the server before the last one is sent.
    @Test
    func queuedSavesAreSentInOrder() async throws {
        let server = SlowSaveServer<String>()
        let queue = DashboardSaveQueue()
        let send = { (value: String) in
            queue.add {
                if case .success = await server.save(value) {
                    return true
                }
                return false
            }
        }
        let step = send("step")
        let last = send("last")
        try await server.waitForRequest()
        #expect(server.received == ["step"])
        server.answer(.failure(SystemPagesServerError(code: "timeout")))
        try await server.waitForRequest()
        #expect(server.received == ["step", "last"])
        server.answer()
        #expect(await step.value == false)
        #expect(await last.value)
    }

    private func save(
        _ value: Int,
        _ saver: DashboardSettingsSaver<Int>,
        _ server: SlowSaveServer<Int>,
        onRefusal: @escaping @MainActor (Int) -> Void = { _ in }
    ) {
        saver.save(value, send: server.save) { _, sent in onRefusal(sent) }
    }

    private func settled(_ saver: DashboardSettingsSaver<Int>, at value: Int) async throws {
        try await SlowSaveServer<Int>.wait(until: { !saver.needsSaving(value) }, "The choice was not saved")
    }
}
