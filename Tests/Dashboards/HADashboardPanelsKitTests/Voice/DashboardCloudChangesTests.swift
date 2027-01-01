@testable import HADashboardPanelsKit
import SwiftUI
import Testing

/// A switch of the Cloud pages shows what the user chose last, whatever order the server answers in.
@MainActor
struct DashboardCloudChangesTests {
    @Test func theRefusalOfAnEarlierChangeDoesNotUndoALaterOne() async throws {
        let changes = DashboardCloudChanges()
        var answers: [CheckedContinuation<String?, Never>] = []
        var refreshes = 0
        let binding = changes.binding("remote", current: false) { _ in
            await withCheckedContinuation { answers.append($0) }
        } onChange: {
            refreshes += 1
        }

        binding.wrappedValue = true
        try await SlowSaveServer<Bool>.wait(until: { answers.count == 1 }, "The first change was not sent")
        binding.wrappedValue = false
        try await SlowSaveServer<Bool>.wait(until: { answers.count == 2 }, "The second change was not sent")
        answers[0].resume(returning: "Refused")
        answers[1].resume(returning: nil)
        try await SlowSaveServer<Bool>.wait(until: { refreshes == 1 }, "The second change was not taken")

        #expect(changes.errorMessage == nil)
        #expect(changes.pending == ["remote": false])
    }

    /// The first change was taken and the second was not: the status has to be read for the switch to say so.
    @Test func theStatusIsReadWhenOnlyTheEarlierChangeWasTaken() async throws {
        let changes = DashboardCloudChanges()
        var answers: [CheckedContinuation<String?, Never>] = []
        var refreshes = 0
        let binding = changes.binding("remote", current: false) { _ in
            await withCheckedContinuation { answers.append($0) }
        } onChange: {
            refreshes += 1
        }
        binding.wrappedValue = true
        try await SlowSaveServer<Bool>.wait(until: { answers.count == 1 }, "The first change was not sent")
        binding.wrappedValue = false
        try await SlowSaveServer<Bool>.wait(until: { answers.count == 2 }, "The second change was not sent")
        answers[0].resume(returning: nil)
        answers[1].resume(returning: "Refused")
        try await SlowSaveServer<Bool>.wait(until: { refreshes == 1 }, "The status was not read")
        #expect(changes.errorMessage == "Refused")
        #expect(changes.pending.isEmpty)
    }

    @Test func aRefusedChangeGoesBackAndIsSaid() async throws {
        let changes = DashboardCloudChanges()
        let binding = changes.binding("remote", current: false) { _ in "Refused" } onChange: {}
        binding.wrappedValue = true
        try await SlowSaveServer<Bool>.wait(until: { changes.errorMessage != nil }, "The refusal was not said")
        #expect(changes.pending.isEmpty)
        #expect(!binding.wrappedValue)
    }
}
