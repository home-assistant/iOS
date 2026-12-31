import SFSafeSymbols
import Shared
import SwiftUI
import WidgetKit

/// When the states on the picture were read, and the way to read them again: a light that was
/// switched somewhere else is not on the picture until the widget is reloaded.
@available(iOS 17, *)
struct WidgetPictureElementsReloadControl: View {
    /// Dark enough for the time to be read on any picture.
    private static let backgroundOpacity = 0.55

    /// `nil` when the server never gave the states: there is no time to show yet.
    let date: Date?
    /// All of it takes the tap, not only the label.
    let frame: CGRect
    let corner: WidgetPictureElementsCorner

    var body: some View {
        WidgetReloadButton(intent: WidgetRefreshAppIntent(kind: .pictureElements)) {
            label
                // Cut short, a time says nothing.
                .fixedSize()
                .padding(.horizontal, DesignSystem.Spaces.one)
                .padding(.vertical, DesignSystem.Spaces.half)
                .background(Capsule().fill(Color.black.opacity(Self.backgroundOpacity)))
                .padding(DesignSystem.Spaces.one)
                .frame(width: frame.width, height: frame.height, alignment: corner.alignment)
                .contentShape(Rectangle())
        }
        // The visible text is a time, so the action is named and the time is its value.
        .accessibilityLabel(Text(L10n.Widgets.refreshTitle))
        .accessibilityValue(date.map { Text($0, style: .time) } ?? Text(verbatim: ""))
        .position(x: frame.midX, y: frame.midY)
    }

    @ViewBuilder
    private var label: some View {
        if let date {
            WidgetRefreshLabel(date: date, color: .white)
        } else {
            Image(systemSymbol: .arrowClockwise)
                .font(.system(size: 9, weight: .semibold))
                .foregroundStyle(Color.white)
        }
    }
}

@available(iOS 17, *)
#Preview {
    ZStack(alignment: .topLeading) {
        Color.gray
        WidgetPictureElementsReloadControl(
            date: Date(),
            frame: CGRect(x: 100, y: 66, width: 100, height: 34),
            corner: .bottomRight
        )
    }
    .frame(width: 200, height: 100)
}
