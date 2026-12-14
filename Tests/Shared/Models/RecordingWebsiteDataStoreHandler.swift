import Foundation
@testable import Shared

/// Records which website data types it was asked to clean.
final class RecordingWebsiteDataStoreHandler: WebsiteDataStoreHandlerProtocol {
    private(set) var cleanedDataTypes: [Set<String>] = []

    func cleanCache(dataTypes: Set<String>, completion: (() -> Void)?) {
        cleanedDataTypes.append(dataTypes)
        completion?()
    }

    func cleanFrontendAssetCacheIfNeeded(completion: ((Bool) -> Void)?) {
        completion?(false)
    }
}
