import AppIntents
import Shared
import SwiftUI

/// The control that reloads a widget.
///
/// In a widget made reloadable with `widgetReloadable(intent:elsewhere:)` it flips the toggle around
/// the widget, which runs the intent and turns the values into placeholders. Anywhere else it runs
/// the intent itself.
@available(iOS 17, macOS 14, *)
struct WidgetReloadButton<Intent: AppIntent, Label: View>: View {
    @Environment(\.widgetReloadTrigger) private var trigger

    let intent: Intent
    @ViewBuilder let label: () -> Label

    var body: some View {
        // No `invalidatableContent()` on the label: with it a tap opens the app and the intent never
        // runs (#6257).
        Group {
            if let trigger {
                Button(action: { trigger.wrappedValue.toggle() }, label: label)
            } else {
                Button(intent: intent, label: label)
            }
        }
        .buttonStyle(.plain)
        .widgetReloadControl()
    }
}

@available(iOS 17, macOS 14, *)
#Preview {
    WidgetReloadButton(intent: WidgetRefreshAppIntent()) {
        WidgetRefreshLabel(date: Date())
    }
    .padding()
}
