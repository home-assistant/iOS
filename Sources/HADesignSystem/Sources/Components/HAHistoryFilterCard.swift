#if !os(watchOS)
import HAIconic
import SFSafeSymbols
import SwiftUI

/// What the history and logbook pages show: the stretch of time, with arrows to the one before
/// and after and a menu of stretches to jump to, and the entities picked, each a chip to take back
/// out. The SwiftUI counterpart of the frontend's `ha-date-range-picker` and the `ha-target-picker`
/// beside it at the top of those panels.
///
/// The label is a formatted string rather than a date range: how a stretch reads is the app's
/// call.
public struct HAHistoryFilterCard: View {
    /// An entity picked.
    public struct Chip: Identifiable, Equatable {
        public let id: String
        public let name: String
        public let icon: MaterialDesignIcons?

        public init(id: String, name: String, icon: MaterialDesignIcons? = nil) {
            self.id = id
            self.name = name
            self.icon = icon
        }
    }

    private let label: String
    private let ranges: [HAToggleButton]
    private let chips: [Chip]
    private let addTitle: String
    private let onSelectRange: (String) -> Void
    private let onPrevious: () -> Void
    private let onNext: () -> Void
    private let onAdd: () -> Void
    private let onRemove: (String) -> Void

    /// - Parameters:
    ///   - ranges: the stretches the label's menu jumps to, by their identifier.
    ///   - addTitle: what the chip that adds an entity says.
    public init(
        label: String,
        ranges: [HAToggleButton],
        chips: [Chip],
        addTitle: String,
        onSelectRange: @escaping (String) -> Void,
        onPrevious: @escaping () -> Void,
        onNext: @escaping () -> Void,
        onAdd: @escaping () -> Void,
        onRemove: @escaping (String) -> Void
    ) {
        self.label = label
        self.ranges = ranges
        self.chips = chips
        self.addTitle = addTitle
        self.onSelectRange = onSelectRange
        self.onPrevious = onPrevious
        self.onNext = onNext
        self.onAdd = onAdd
        self.onRemove = onRemove
    }

    public var body: some View {
        HACard {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.oneAndHalf) {
                HStack(spacing: DesignSystem.Spaces.one) {
                    Button(action: onPrevious) {
                        Image(systemSymbol: .chevronLeft)
                            .frame(width: Self.arrowSize, height: Self.arrowSize)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(HADesignSystemEnvironment.current.strings.previousPeriod))
                    Menu {
                        ForEach(ranges) { range in
                            Button(range.label) { onSelectRange(range.id) }
                        }
                    } label: {
                        HStack(spacing: DesignSystem.Spaces.half) {
                            MaterialDesignIconsImage(icon: .calendarIcon, size: Self.iconSize)
                            Text(label)
                                .font(DesignSystem.Font.headline)
                                .lineLimit(2)
                                .multilineTextAlignment(.center)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    Button(action: onNext) {
                        Image(systemSymbol: .chevronRight)
                            .frame(width: Self.arrowSize, height: Self.arrowSize)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(HADesignSystemEnvironment.current.strings.nextPeriod))
                }
                FlowLayout(spacing: DesignSystem.Spaces.one) {
                    ForEach(chips) { chip in
                        HAInputChip(chip.name, icon: chip.icon, onRemove: { onRemove(chip.id) })
                    }
                    HAAddChipButton(addTitle, icon: .plusIcon, action: onAdd)
                }
            }
            .padding(DesignSystem.Spaces.two)
        }
    }

    private static let arrowSize: CGFloat = 32
    private static let iconSize: CGFloat = 18
}

private let sampleRanges = [
    HAToggleButton(id: "today", label: "Today"),
    HAToggleButton(id: "yesterday", label: "Yesterday"),
]

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAHistoryFilterCard(
            label: "18 Dec 2026, 09:00 – 12:00",
            ranges: sampleRanges,
            chips: [
                .init(id: "sensor.living_room", name: "Living room temperature", icon: .thermometerIcon),
                .init(id: "light.kitchen", name: "Kitchen light", icon: .lightbulbIcon),
            ],
            addTitle: "Add entity",
            onSelectRange: { _ in },
            onPrevious: {},
            onNext: {},
            onAdd: {},
            onRemove: { _ in }
        )
        HAHistoryFilterCard(
            label: "Today",
            ranges: sampleRanges,
            chips: [],
            addTitle: "Add entity",
            onSelectRange: { _ in },
            onPrevious: {},
            onNext: {},
            onAdd: {},
            onRemove: { _ in }
        )
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAHistoryFilterCard: FrontendComponent {
    public static var frontendComponentName: String { "ha-date-range-picker" }
    public static var frontendComponentVersion: String { "2026-12-18" }
}

#endif
