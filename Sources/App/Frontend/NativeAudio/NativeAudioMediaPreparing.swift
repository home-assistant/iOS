import Foundation

@MainActor
protocol NativeAudioMediaPreparing {
    func prepare(_ entry: NativeAudioQueueItem) throws -> NativeAudioMediaContext.Prepared
}
