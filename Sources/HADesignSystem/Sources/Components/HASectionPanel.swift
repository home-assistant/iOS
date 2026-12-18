#if !os(watchOS)
import SwiftUI

/// The rounded panel behind a section of a dashboard that is given a background: a little room
/// around the section's cards, on a wash of colour. The frontend's `.section-container` with
/// `has-background`.
public struct HASectionPanel<Content: View>: View {
    private let fill: Color
    private let content: Content

    /// `--ha-section-border-radius`, which defaults to `--ha-border-radius-xl`.
    public static var cornerRadius: CGFloat {
        DesignSystem.CornerRadius.two
    }

    /// The room the panel takes around its section: `--ha-space-2`.
    public static var padding: CGFloat {
        DesignSystem.Spaces.one
    }

    public init(fill: Color, @ViewBuilder content: () -> Content) {
        self.fill = fill
        self.content = content()
    }

    public var body: some View {
        content
            .padding(Self.padding)
            .background {
                RoundedRectangle(cornerRadius: Self.cornerRadius)
                    .fill(fill)
            }
    }
}

#Preview {
    HASectionPanel(fill: Color.haPrimary.opacity(0.2)) {
        HATileCard(icon: .lightbulbIcon, primary: "Ceiling", secondary: "On")
    }
    .padding()
}

extension HASectionPanel: FrontendComponent {
    public static var frontendComponentName: String {
        "hui-sections-view"
    }

    public static var frontendComponentVersion: String {
        "2026-12-18"
    }
}
#endif
