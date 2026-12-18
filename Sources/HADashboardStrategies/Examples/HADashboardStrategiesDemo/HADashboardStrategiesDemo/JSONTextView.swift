import Foundation
import HADashboardKit
import SwiftUI

/// A configuration as the JSON the frontend would hold for it, keys sorted.
struct JSONTextView: View {
    let value: HADashboardValue

    var body: some View {
        ScrollView([.vertical, .horizontal]) {
            Text(json)
                .font(.caption.monospaced())
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
        }
    }

    private var json: String {
        let options: JSONSerialization.WritingOptions = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        guard let data = try? JSONSerialization.data(withJSONObject: value.anyValue, options: options) else {
            return "\(value)"
        }
        return String(decoding: data, as: UTF8.self)
    }
}

#Preview {
    JSONTextView(value: ["type": "tile", "entity": "light.kitchen", "features": [["type": "light-brightness"]]])
}
