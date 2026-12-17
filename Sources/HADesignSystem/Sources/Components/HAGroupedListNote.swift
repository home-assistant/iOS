#if !os(watchOS)
import SwiftUI

/// A line in place of the rows of a grouped list that has none: "None".
public struct HAGroupedListNote: View {
    private let text: String

    public init(_ text: String) {
        self.text = text
    }

    public var body: some View {
        Text(text)
            .font(.system(size: 14))
            .foregroundStyle(.secondary)
            .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
            .padding(.horizontal, DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity)
            .background(Color.haCardBackground)
    }
}

#Preview {
    HAGroupedList(header: "Attributes") {
        HAGroupedListNote("None")
    }
    .padding()
}
#endif
