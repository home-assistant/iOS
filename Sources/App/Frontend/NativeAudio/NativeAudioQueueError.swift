import Foundation

enum NativeAudioQueueError: String, Error {
    case invalidQueue = "invalid_queue"
    case invalidResource = "invalid_resource"
    case itemNotFound = "item_not_found"
    case staleQueue = "stale_queue"
}
