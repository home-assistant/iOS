#if !os(watchOS)
import SwiftUI

/// Text as it is written in a file: YAML, a template, an id. In one width of letter, never
/// wrapped, and there to be selected and copied. What the frontend shows in `ha-code-editor`
/// when it is read-only.
///
/// It is as wide as its longest line: put it where it can scroll sideways.
public struct HACodeText: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .font(.system(size: 13, design: .monospaced))
            .textSelection(.enabled)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    ScrollView([.vertical, .horizontal]) {
        HACodeText("entity_id: light.ceiling\nstate: \"on\"\nattributes:\n  brightness: 180")
            .padding()
    }
}

extension HACodeText: FrontendComponent {
    public static var frontendComponentName: String {
        "ha-code-editor"
    }

    public static var frontendComponentVersion: String {
        "2026-12-18"
    }
}
#endif
