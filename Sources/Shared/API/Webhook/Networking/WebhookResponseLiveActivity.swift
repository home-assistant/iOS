import Foundation
import PromiseKit

public extension WebhookResponseIdentifier {
    static var liveActivity: Self { .init(rawValue: "liveActivity") }
}

/// Replaces any older in-flight or queued Live Activity webhook for the same `(server, tag)`.
/// Background-session reconciliation is dispatched by `WebhookManager` with the persisted
/// `generation` and `activityID` metadata so immediate uploads and stale completions cannot
/// overwrite a newer activity's bookkeeping.
struct WebhookResponseLiveActivity: WebhookResponseHandler {
    init(api: HomeAssistantAPI) {}

    static func shouldReplace(request current: WebhookRequest, with proposed: WebhookRequest) -> Bool {
        guard let currentTag = (current.data as? [String: Any])?["tag"] as? String,
              let proposedTag = (proposed.data as? [String: Any])?["tag"] as? String else {
            return false
        }
        return currentTag == proposedTag
    }

    func handle(
        request: Promise<WebhookRequest>,
        result: Promise<Any>
    ) -> Guarantee<WebhookResponseHandlerResult> {
        result.then { _ in
            Guarantee.value(WebhookResponseHandlerResult.default)
        }.recover { _ in
            Guarantee.value(WebhookResponseHandlerResult.default)
        }
    }
}
