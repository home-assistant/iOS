import Foundation
import HADashboardUIKit

/// What is said of a My link that leads nowhere (`ui.panel.my.*`), the frontend's links written
/// out as their words.
public struct DashboardsMyLinkStrings: Sendable {
    /// `not_supported`, its `{link}` being `faq_link`.
    public var notSupported = "This redirect is not supported by your Home Assistant instance. Check the "
        + "My Home Assistant FAQ for the supported redirects and the version they where introduced."
    /// `component_not_loaded`, given the integration's name.
    public var componentNotLoaded: @Sendable (_ integration: String) -> String = {
        "This redirect is not supported by your Home Assistant instance. You need the integration \($0) to use "
            + "this redirect."
    }

    /// `no_supervisor`, its `{docs_link}` being `documentation`.
    public var noSupervisor = "This redirect is not supported by your Home Assistant installation. It needs the "
        + "Home Assistant OS installation method. For more information, see the documentation."
    /// `not_app`, its `{link}` being `download_app`.
    public var notApp = "This redirect only works from a mobile device that has the Home Assistant Companion app "
        + "installed. Click here to download the app."
    public var urlError = "The provided URL is invalid."
    public var error = "An unknown error occurred"
    /// `faq_link`.
    public var faqLink = "My Home Assistant FAQ"
    /// Where `not_supported` links to.
    public var faqAddress = "https://my.home-assistant.io/faq.html#supported-pages"

    public init() {}

    /// What the frontend's error screen says for a failure.
    public func message(for failure: MyLinkFailure, integrationName: (String) -> String = { $0 }) -> String {
        switch failure.kind {
        case .notSupported: notSupported
        case .noComponent: componentNotLoaded(integrationName(failure.component ?? ""))
        case .noSupervisor: noSupervisor
        case .notApp: notApp
        case .urlError: urlError
        case .unknown: error
        }
    }
}
