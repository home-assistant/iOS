import Foundation
import PromiseKit

public extension WebhookResponseIdentifier {
    static var liveActivity: Self { .init(rawValue: "liveActivity") }
}

/// Replaces any older in-flight or queued Live Activity webhook for the same `(server, tag)` and
/// reconciles background fallback completions that finish after process termination.
struct WebhookResponseLiveActivity: WebhookResponseHandler {
    let api: HomeAssistantAPI

    init(api: HomeAssistantAPI) {
        self.api = api
    }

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
        let server = api.server
        return firstly {
            when(fulfilled: request, result)
        }.map { webhookRequest, _ in
            #if os(iOS) && !targetEnvironment(macCatalyst)
            if #available(iOS 17.2, *),
               webhookRequest.type == LiveActivityRegistry.webhookTypeToken,
               let data = webhookRequest.data as? [String: Any],
               let tag = data["tag"] as? String,
               let tokenHex = data["push_token"] as? String {
                LiveActivityRegistry.reconcileBackgroundTokenDelivery(
                    tag: tag,
                    tokenHex: tokenHex,
                    server: server
                )
            }
            #endif
            return WebhookResponseHandlerResult.default
        }.recover { _ in
            Guarantee.value(WebhookResponseHandlerResult.default)
        }
    }
}
