import Foundation
import PromiseKit

public extension WebhookResponseIdentifier {
    static var liveActivity: Self { .init(rawValue: "liveActivity") }
}

/// Replaces any in-flight or queued Live Activity webhook for the same `(server, tag)` so a
/// delayed background fallback or timed-out upload cannot overwrite a newer token in Core.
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
