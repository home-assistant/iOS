import Combine
import Foundation

/// Renders a changing set of templates, each through its own `TemplateRenderer`, and publishes the
/// results keyed by template source.
///
/// The complication preview uses it for the templates in customized slots. Their number depends on
/// the user's formulas, so they can't each get a fixed renderer like the main template does.
@MainActor
final class TemplateRendererGroup: ObservableObject {
    /// Successful renders keyed by template source. A template that is still loading or failed is
    /// left out, so its slot renders empty, like on the watch.
    @Published private(set) var rendered: [String: String] = [:]

    private let makeRenderer: () -> TemplateRenderer
    private var renderers: [String: TemplateRenderer] = [:]
    private var subscriptions: [String: AnyCancellable] = [:]

    init(makeRenderer: @escaping () -> TemplateRenderer) {
        self.makeRenderer = makeRenderer
    }

    /// Starts rendering the templates new to the set and drops the ones no longer in it. Templates
    /// already in the set keep their renderer and their last result.
    func update(templates: Set<String>, skipDelay: Bool = false) {
        for template in Set(renderers.keys).subtracting(templates) {
            renderers[template] = nil
            subscriptions[template] = nil
            rendered[template] = nil
        }
        for template in templates where renderers[template] == nil {
            let renderer = makeRenderer()
            renderers[template] = renderer
            subscriptions[template] = renderer.$output.sink { [weak self] output in
                var value: String?
                if case let .success(result) = output {
                    value = result
                }
                if self?.rendered[template] != value {
                    self?.rendered[template] = value
                }
            }
            renderer.updateTemplate(template, skipDelay: skipDelay)
        }
    }
}
