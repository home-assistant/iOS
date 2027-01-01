import SwiftUI

/// A picture or a piece of media by its address: `ha-selector-media` as a dashboard's pictures use
/// it. What the server's media browser wrote (its id with the kind and the thumbnail) is shown by
/// its id and kept whole until the address is typed over.
struct DashboardMediaField: View {
    let request: DashboardSelectorRequest

    var body: some View {
        DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
            HAInput(
                label: request.label,
                text: Binding(
                    get: { request.value?.stringValue ?? request.value?["media_content_id"]?.stringValue ?? "" },
                    set: { request.$value.wrappedValue = $0.isEmpty ? nil : .string($0) }
                ),
                isRequired: request.isRequired,
                keepsCase: true,
                type: .url,
                isDisabled: request.isDisabled
            )
            if let helper = request.helper {
                HAInputHelperText(helper)
            }
        }
    }
}

#Preview {
    DashboardMediaField(request: DashboardSelectorRequest(
        selector: .media(options: .object([:])),
        value: .constant("/local/plan.png"),
        label: "Image"
    ))
    .padding()
}
