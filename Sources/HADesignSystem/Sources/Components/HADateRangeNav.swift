#if !os(watchOS)
import HAIconic
import SwiftUI

/// The stretch of time a page shows, with arrows to the one before and after: one pill of three
/// parts. The SwiftUI counterpart of the frontend's `ha-date-range-nav`.
///
/// The label is a formatted string rather than a range: how a stretch reads is the caller's call.
/// A tap on it is the caller's too: the frontend opens its range picker there.
public struct HADateRangeNav: View {
    private let label: String
    private let isDisabled: Bool
    private let onPrevious: () -> Void
    private let onNext: () -> Void
    private let onPick: () -> Void

    /// `--ha-assist-chip-container-shape`, and the 32-point icon buttons either side.
    private static let cornerRadius: CGFloat = 10
    private static let buttonSize: CGFloat = 32
    private static let iconSize: CGFloat = 20

    public init(
        label: String,
        isDisabled: Bool = false,
        onPrevious: @escaping () -> Void,
        onNext: @escaping () -> Void,
        onPick: @escaping () -> Void
    ) {
        self.label = label
        self.isDisabled = isDisabled
        self.onPrevious = onPrevious
        self.onNext = onNext
        self.onPick = onPick
    }

    public var body: some View {
        HStack(spacing: .zero) {
            arrow(.chevronLeftIcon, label: HADesignSystemEnvironment.current.strings.previousPeriod, action: onPrevious)
            divider
            Button(action: onPick) {
                HStack(spacing: DesignSystem.Spaces.one) {
                    MaterialDesignIconsImage(icon: .calendarIcon, size: 18)
                    Text(label)
                        .font(.system(size: 14))
                        .lineLimit(1)
                }
                .foregroundStyle(Color(uiColor: .label))
                .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                .frame(height: Self.buttonSize)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            divider
            arrow(.chevronRightIcon, label: HADesignSystemEnvironment.current.strings.nextPeriod, action: onNext)
        }
        .overlay(
            RoundedRectangle(cornerRadius: Self.cornerRadius)
                .strokeBorder(FrontendColors.outlineColor.color, lineWidth: DesignSystem.Border.Width.default)
        )
        .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius))
        .fixedSize()
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1)
    }

    private var divider: some View {
        Rectangle()
            .fill(Color.haDivider)
            .frame(width: DesignSystem.Border.Width.default, height: Self.buttonSize)
    }

    private func arrow(_ icon: MaterialDesignIcons, label: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            MaterialDesignIconsImage(icon: icon, size: Self.iconSize)
                .foregroundStyle(Color(uiColor: .label))
                .frame(width: Self.buttonSize, height: Self.buttonSize)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(label))
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HADateRangeNav(label: "Dec 18, 2:00 AM – Dec 18, 5:00 AM", onPrevious: {}, onNext: {}, onPick: {})
        HADateRangeNav(
            label: "Dec 18, 2:00 AM – Dec 18, 5:00 AM",
            isDisabled: true,
            onPrevious: {},
            onNext: {},
            onPick: {}
        )
    }
    .padding()
}

extension HADateRangeNav: FrontendComponent {
    public static var frontendComponentName: String { "ha-date-range-nav" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
