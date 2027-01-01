import HADashboardUIKit
import SwiftUI

/// The developer tools' template editor (`tools-template`), drawn the way the app's settings are:
/// the template, rendered on the server as it is typed and again whenever what it reads changes,
/// with what the server says is wrong with it.
public struct DashboardTemplateToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var template: String
    @State private var result = DashboardTemplateState()
    /// Whether the template was rendered once already: the first time it is rendered at once.
    @State private var hasRendered = false

    /// The frontend's `DEMO_TEMPLATE`.
    public static var demoTemplate: String {
        """
        {## Imitate available variables: ##}
        {% set my_test_json = {
          "temperature": 25,
          "unit": "°C"
        } %}

        The temperature is {{ my_test_json.temperature }} {{ my_test_json.unit }}.

        {% if is_state("sun.sun", "above_horizon") -%}
          The sun rose {{ relative_time(states.sun.sun.last_changed) }} ago.
        {%- else -%}
          The sun will rise at {{ as_timestamp(state_attr("sun.sun", "next_rising")) | timestamp_local }}.
        {%- endif %}

        For loop example getting entity values in the weather domain:

        {% for state in states.weather -%}
          {%- if loop.first %}The {% elif loop.last %} and the {% else %}, the {% endif -%}
          {{ state.name | lower }} is {{state.state_with_unit}}
        {%- endfor %}.
        """
    }

    /// How long typing has to pause before the template is rendered again.
    private static var debounce: Duration {
        .milliseconds(500)
    }

    public init(host: Host, template: String = Self.demoTemplate) {
        self.host = host
        self._template = State(initialValue: template)
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        HAInsetList {
            Section {
                TextEditor(text: $template)
                    .haFont(.footnote.monospaced())
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .frame(minHeight: 220)
                    .haCodeEditorSurface()
                Button(strings.templateReset) {
                    template = Self.demoTemplate
                }
            } header: {
                Text(strings.templateEditor)
            } footer: {
                Text(strings.templateDescription)
            }
            Section(strings.templateResult) {
                if let error = result.error {
                    Text(error.message)
                        .haFont(.footnote.monospaced())
                        .foregroundStyle(error.level.isWarning ? Color.haWarningColor : Color.haErrorColor)
                        .textSelection(.enabled)
                }
                if let type = result.type, type != .unknown {
                    Text("\(strings.templateResultType): \(type.rawValue)")
                        .haFont(.footnote)
                        .haTextStyle(.secondary)
                }
                if let rendered = result.rendered {
                    Text(rendered)
                        .haFont(.footnote.monospaced())
                        .textSelection(.enabled)
                } else if result.error == nil {
                    Text(strings.templateResultPlaceholder)
                        .haTextStyle(.secondary)
                }
            }
        }
        .navigationTitle(strings.toolsTemplate)
        .navigationBarTitleDisplayMode(.inline)
        .task(id: template) {
            await render()
        }
    }

    /// `render_template` with `strict` and `report_errors`, as the frontend subscribes: again
    /// after every pause in typing, for as long as the page is shown.
    private func render() async {
        if hasRendered {
            do {
                try await Task.sleep(for: Self.debounce)
            } catch {
                return
            }
        }
        hasRendered = true
        let request = DashboardTemplateRequest(template: template, strict: true, reportsErrors: true)
        var state = DashboardTemplateState()
        for await message in host.context.renderTemplate(request) {
            state.apply(message)
            result = state
        }
    }
}

#Preview {
    NavigationStack {
        DashboardTemplateToolPage(host: DashboardPanelsPreviewHost())
    }
}
