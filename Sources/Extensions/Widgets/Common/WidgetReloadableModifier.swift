import AppIntents
import Shared
import SwiftUI

/// Turns a widget's values into placeholders from the tap on its reload control until the next
/// entry arrives. See `WidgetReloadToggleStyle` for how.
@available(iOS 17, macOS 14, *)
struct WidgetReloadableModifier<Intent: AppIntent>: ViewModifier {
    let isReloadable: Bool
    let intent: Intent
    /// Where a tap that misses every control of the widget goes. The toggle would reload the widget.
    let elsewhere: URL

    func body(content: Content) -> some View {
        // The tiles of a widget are controls inside this toggle, which was only tried on iOS 27. Older
        // versions keep the plain button, and their values pulse instead of becoming placeholders.
        if #available(iOS 27, macOS 27, *), isReloadable {
            Toggle(isOn: false, intent: intent) {
                content.widgetReloadSurroundings {
                    Link(destination: elsewhere) {
                        Color.clear.contentShape(Rectangle())
                    }
                    .accessibilityHidden(true)
                }
            }
            .toggleStyle(WidgetReloadToggleStyle())
        } else {
            content
        }
    }
}

@available(iOS 17, macOS 14, *)
extension View {
    /// Makes this widget show placeholders while it reloads. Its reload control has to be a
    /// `WidgetReloadButton`.
    /// - Parameters:
    ///   - isReloadable: Whether it has anything to reload, and so a control that does it.
    ///   - intent: What the reload control runs.
    ///   - elsewhere: Where a tap that misses every control of the widget goes.
    func widgetReloadable(_ isReloadable: Bool = true, intent: some AppIntent, elsewhere: URL) -> some View {
        modifier(WidgetReloadableModifier(isReloadable: isReloadable, intent: intent, elsewhere: elsewhere))
    }
}
