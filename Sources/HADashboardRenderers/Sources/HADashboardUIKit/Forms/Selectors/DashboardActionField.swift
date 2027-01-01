import SwiftUI

/// What a tap does: the frontend's `hui-action-editor`. A list of what a card can do, and under it
/// what the one picked needs: where to go, which address to open, which action to perform.
struct DashboardActionField: View {
    @EnvironmentObject private var context: DashboardContext
    let request: DashboardSelectorRequest
    let options: HADashboardValue

    private static let defaultId = "default"

    private var words: DashboardFrontendWords { context.strings.form.words }
    private var value: HADashboardValue? { request.value }

    private var type: HADashboardActionType? {
        value?["action"]?.stringValue.map { word in
            let type = HADashboardActionType(rawValue: word) ?? .unknown
            return type == .callService ? .performAction : type
        }
    }

    private var offered: [HADashboardActionType] {
        let named = options["actions"]?.stringArrayValue?.compactMap(HADashboardActionType.init)
        var offered = named ?? HADashboardActionType.offered
        if let entityId = request.contextEntityId, type != .toggle,
           Domain(entityId: entityId)?.canBeToggled != true {
            offered.removeAll { $0 == .toggle }
        }
        if let type, !offered.contains(type) {
            offered.append(type)
        }
        return offered
    }

    var body: some View {
        DashboardFieldStack(spacing: DesignSystem.Spaces.two) {
            DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
                HASelect(label: request.markedLabel, options: choices, selection: Binding(
                    get: { value?["action"]?.stringValue == nil ? Self.defaultId : type?.rawValue ?? Self.defaultId },
                    set: pick
                ))
                .disabled(request.isDisabled)
                if let helper = request.helper {
                    HAInputHelperText(helper)
                }
            }
            details
        }
    }

    private var choices: [HASelectOption<String>] {
        var choices = offered.map { HASelectOption(id: $0.rawValue, title: title($0)) }
        if !request.isRequired {
            var title = words.text("action-editor.actions.default_action")
            if let word = options["default_action"]?.stringValue {
                title += " (\(words.text("action-editor.actions.\(word)").localizedLowercase))"
            }
            choices.insert(HASelectOption(id: Self.defaultId, title: title), at: 0)
        }
        return choices
    }

    private func title(_ type: HADashboardActionType) -> String {
        type == .unknown ? value?["action"]?.stringValue ?? "" : words.text("action-editor.actions.\(type.rawValue)")
    }

    /// Takes up another action. What the last one needed goes with it, except the address of a page,
    /// which one kind of link hands to the other. What it asks before it runs stays.
    private func pick(_ id: String) {
        guard id != Self.defaultId else {
            request.$value.wrappedValue = nil
            return
        }
        guard id != type?.rawValue else {
            return
        }
        var action: [String: HADashboardValue] = ["action": .string(id)]
        action["confirmation"] = value?["confirmation"]
        switch HADashboardActionType(rawValue: id) {
        case .url: action["url_path"] = value?["navigation_path"]
        case .navigate: action["navigation_path"] = value?["url_path"]
        default: break
        }
        request.$value.wrappedValue = .object(action)
    }

    @ViewBuilder
    private var details: some View {
        switch type {
        case .navigate:
            field(.navigation(options: .object([:])), key: "navigation_path", label: "action-editor.navigation_path")
        case .url:
            field(.text(HADashboardTextSelector(type: .url)), key: "url_path", label: "action-editor.url_path")
        case .assist:
            field(.assistPipeline(includeLastUsed: true), key: "pipeline_id", label: "action-editor.pipeline_id")
            field(.boolean, key: "start_listening", label: "action-editor.start_listening")
        case .performAction:
            // Its form is the automations' editor's, which the dashboard's host draws; without one
            // the action is written as it is stored.
            DashboardSelectorView(request: DashboardSelectorRequest(
                selector: .unknown(type: Self.performAction, options: .object([:])),
                value: request.$value,
                label: words.text("action-editor.actions.perform-action"),
                isDisabled: request.isDisabled,
                fieldContext: request.fieldContext
            ))
        default:
            EmptyView()
        }
    }

    /// The type the host is asked for the form of an action by.
    static let performAction = "perform_action"

    private func field(_ selector: HADashboardSelector, key: String, label: String) -> some View {
        DashboardSelectorView(
            selector: selector,
            value: Binding(
                get: { value?[key] },
                set: { newValue in
                    var action = value?.objectValue ?? [:]
                    action[key] = newValue
                    request.$value.wrappedValue = .object(action)
                }
            ),
            label: words.text(label),
            isDisabled: request.isDisabled
        )
    }
}

#Preview {
    DashboardActionField(
        request: DashboardSelectorRequest(
            selector: .uiAction(options: ["default_action": "more-info"]),
            value: .constant(["action": "navigate", "navigation_path": "/lovelace/0"]),
            label: "Tap behavior"
        ),
        options: ["default_action": "more-info"]
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
