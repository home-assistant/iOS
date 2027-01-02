import SwiftUI

/// The fields and texts that make up one field of a form, one under the other. In a `Form` whose
/// rows are the system's (`HAComponentStyle.platformRow`) they are not stacked: each is a row.
public struct DashboardFieldStack<Content: View>: View {
    @Environment(\.haComponentStyle) private var style
    private let spacing: CGFloat
    private let content: Content

    public init(spacing: CGFloat, @ViewBuilder content: () -> Content) {
        self.spacing = spacing
        self.content = content()
    }

    public var body: some View {
        if style == .platformRow {
            content
        } else {
            VStack(alignment: .leading, spacing: spacing) { content }
        }
    }
}

#Preview {
    Form {
        DashboardFieldStack(spacing: DesignSystem.Spaces.half) {
            HAInput(label: "Name", text: .constant("Morning lights"))
            HAInputHelperText("What it is called.")
        }
    }
    .haComponentStyle(.platformRow)
}
