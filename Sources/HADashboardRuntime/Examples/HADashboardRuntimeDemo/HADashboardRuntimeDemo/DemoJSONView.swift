import HADashboardRuntime
import SwiftUI

/// A generated view's configuration, as the JSON a renderer is handed.
struct DemoJSONView: View {
    let title: String
    let value: HADashboardValue

    private var text: String {
        let data = (try? JSONSerialization.data(
            withJSONObject: value.anyValue,
            options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes, .fragmentsAllowed]
        )) ?? Data()
        return String(decoding: data, as: UTF8.self)
    }

    var body: some View {
        ScrollView([.vertical, .horizontal]) {
            Text(text)
                .font(.system(.footnote, design: .monospaced))
                .textSelection(.enabled)
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                ShareLink(item: text)
            }
        }
    }
}

#Preview {
    NavigationStack {
        DemoJSONView(title: "Tile", value: ["type": "tile", "entity": "light.ceiling"])
    }
}
