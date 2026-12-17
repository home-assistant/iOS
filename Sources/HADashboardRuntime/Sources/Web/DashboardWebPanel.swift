import Foundation

/// A page of the sidebar that is somebody else's web page, and stays one: a site the user put
/// there, or the interface an add-on serves. Nothing of it can be drawn natively, so a renderer
/// shows it in a web view.
public enum DashboardWebPanel: Hashable, Sendable {
    /// A page of the user's choosing: the frontend's `iframe` panel, with the address it loads.
    case webpage(url: String)
    /// The interface of an add-on, which the server passes through under a session of its own
    /// (ingress): the frontend's `app` panel.
    case addon(slug: String)

    /// The panel as the server lists it, when it is one of these.
    ///
    /// - Parameter panel: an entry of `get_panels`.
    public init?(panel: HADashboardValue) {
        let configuration = panel["config"]
        switch panel["component_name"]?.stringValue.flatMap(Component.init(rawValue:)) {
        case .iframe:
            guard let url = configuration?["url"]?.stringValue, !url.isEmpty else {
                return nil
            }
            self = .webpage(url: url)
        case .app:
            guard let slug = configuration?["addon"]?.stringValue, !slug.isEmpty else {
                return nil
            }
            self = .addon(slug: slug)
        case .custom:
            // What a server from before add-ons had a panel of their own registers them as.
            guard let slug = configuration?["ingress"]?.stringValue, !slug.isEmpty else {
                return nil
            }
            self = .addon(slug: slug)
        case nil:
            return nil
        }
    }

    /// The add-on an address leads to when it names one outright rather than by its panel:
    /// `/app/<slug>`, and `/hassio/ingress/<slug>` as older dashboards link to it.
    ///
    /// - Parameter address: the address of a page, without query or fragment.
    public init?(address: String) {
        let components = address.split(separator: "/", omittingEmptySubsequences: true).map(String.init)
        if components.count == 2, components[0] == Component.app.rawValue {
            self = .addon(slug: components[1])
        } else if components.count == 3, components[0] == "hassio", components[1] == "ingress" {
            self = .addon(slug: components[2])
        } else {
            return nil
        }
    }

    /// The kinds of panel that are a web page, by the component the server registers them under.
    public enum Component: String, CaseIterable, Sendable {
        case iframe
        case app
        case custom
    }
}
