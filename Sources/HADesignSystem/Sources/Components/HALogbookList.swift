#if !os(watchOS)
import HAIconic
import SwiftUI

/// What happened, newest first, under the day it happened on: the activity page's list. The
/// SwiftUI counterpart of the frontend's `ha-logbook-renderer` and its `ha-logbook-entry` rows, in
/// their `list` layout on a phone and their `timeline` layout where there is room.
public struct HALogbookList: View {
    @Environment(\.horizontalSizeClass) private var sizeClass

    private let days: [HALogbookListDay]
    private let onOpen: (HALogbookListEntry) -> Void

    private static let horizontalPadding: CGFloat = 16
    private static let railWidth: CGFloat = 2

    public init(days: [HALogbookListDay], onOpen: @escaping (HALogbookListEntry) -> Void) {
        self.days = days
        self.onOpen = onOpen
    }

    private var isWide: Bool {
        sizeClass == .regular
    }

    public var body: some View {
        LazyVStack(alignment: .leading, spacing: .zero) {
            ForEach(days) { day in
                // `h4.date`: medium, 8 above and 8 around.
                Text(day.title)
                    .font(.system(size: 14, weight: .medium))
                    .padding(.horizontal, Self.horizontalPadding)
                    .padding(.top, DesignSystem.Spaces.two)
                    .padding(.bottom, DesignSystem.Spaces.one)
                    .accessibilityAddTraits(.isHeader)
                ForEach(Array(day.entries.enumerated()), id: \.element.id) { index, entry in
                    let isFirst = index == 0, isLast = index + 1 == day.entries.count
                    Button {
                        onOpen(entry)
                    } label: {
                        if isWide {
                            timelineRow(entry, isFirst: isFirst, isLast: isLast)
                        } else {
                            listRow(entry, isFirst: isFirst, isLast: isLast)
                        }
                    }
                    .buttonStyle(.plain)
                    .accessibilityElement(children: .combine)
                }
            }
        }
    }

    // MARK: - List layout

    /// `layout-list`: a 10-point dot on the rail, the name with the value at the end, then where
    /// and when, then the cause, and a chevron.
    private func listRow(_ entry: HALogbookListEntry, isFirst: Bool, isLast: Bool) -> some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.one) {
            rail(isFirst: isFirst, isLast: isLast, nodeTop: 15, gap: 9) {
                dot(entry)
            }
            .frame(width: 28)
            HStack(spacing: DesignSystem.Spaces.one) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                    HStack(alignment: .firstTextBaseline, spacing: DesignSystem.Spaces.one) {
                        Text(entry.subject)
                            .font(.system(size: 14, weight: .medium))
                            .lineLimit(1)
                        Spacer(minLength: .zero)
                        if let value = entry.value {
                            Text(value)
                                .font(.system(size: 14))
                                .multilineTextAlignment(.trailing)
                                .layoutPriority(1)
                        }
                    }
                    HStack(spacing: DesignSystem.Spaces.one) {
                        Text(entry.context ?? "")
                            .lineLimit(1)
                        Spacer(minLength: .zero)
                        Text(entry.time)
                            .monospacedDigit()
                    }
                    .font(.system(size: 12))
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    if let cause = entry.cause {
                        causeLine(cause)
                    }
                }
                .padding(.vertical, DesignSystem.Spaces.one)
                MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .accessibilityHidden(true)
            }
            .frame(minHeight: 60)
            .overlay(alignment: .bottom) { divider(isLast: isLast) }
        }
        .padding(.horizontal, Self.horizontalPadding)
        .contentShape(Rectangle())
    }

    // MARK: - Timeline layout

    /// `layout-timeline`: the time in a column of its own, a tinted node with the icon on the
    /// rail, then "name → value", where, and the cause.
    private func timelineRow(_ entry: HALogbookListEntry, isFirst: Bool, isLast: Bool) -> some View {
        HStack(alignment: .center, spacing: DesignSystem.Spaces.oneAndHalf) {
            Text(entry.time)
                .font(.system(size: 12))
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .monospacedDigit()
                .lineLimit(1)
                .frame(width: 72, alignment: .trailing)
            rail(isFirst: isFirst, isLast: isLast, nodeTop: nil, gap: 22) {
                node(entry)
            }
            .frame(width: 36)
            VStack(alignment: .leading, spacing: 2) {
                primaryLine(entry)
                if let context = entry.context {
                    Text(context)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .lineLimit(1)
                }
                if let cause = entry.cause {
                    causeLine(cause)
                }
            }
            .padding(.vertical, DesignSystem.Spaces.one)
            .frame(maxWidth: .infinity, minHeight: 72, alignment: .leading)
            .overlay(alignment: .bottom) { divider(isLast: isLast) }
        }
        .padding(.horizontal, Self.horizontalPadding)
        .contentShape(Rectangle())
    }

    private func primaryLine(_ entry: HALogbookListEntry) -> Text {
        var text = Text(entry.subject).font(.system(size: 14, weight: .medium))
        if let value = entry.value {
            text = text
                + (entry.valueIsState ? Text(" → ").foregroundColor(Color.haDisabled) : Text(" "))
                + Text(value)
        }
        return text.font(.system(size: 14))
    }

    // MARK: - Pieces

    private func causeLine(_ cause: HALogbookListEntry.Cause) -> some View {
        (
            Text(cause.phrase)
                + (cause.name.map { Text($0).fontWeight(.medium).foregroundColor(Color(uiColor: .label)) } ?? Text(""))
        )
        .font(.system(size: 12))
        .foregroundStyle(Color(uiColor: .secondaryLabel))
        .lineLimit(1)
    }

    private func divider(isLast: Bool) -> some View {
        Rectangle()
            .fill(isLast ? Color.clear : Color.haDivider)
            .frame(height: DesignSystem.Border.Width.default)
    }

    /// The rail through a day's rows, broken around the node.
    private func rail(
        isFirst: Bool,
        isLast: Bool,
        nodeTop: CGFloat?,
        gap: CGFloat,
        @ViewBuilder node: () -> some View
    ) -> some View {
        let node = node()
        return GeometryReader { proxy in
            let center = nodeTop.map { $0 + 5 } ?? proxy.size.height / 2
            ZStack(alignment: .top) {
                Rectangle()
                    .fill(isFirst ? Color.clear : Color.haDivider)
                    .frame(width: Self.railWidth, height: max(center - gap, 0))
                    .frame(maxHeight: .infinity, alignment: .top)
                Rectangle()
                    .fill(isLast ? Color.clear : Color.haDivider)
                    .frame(width: Self.railWidth, height: max(proxy.size.height - center - gap, 0))
                    .frame(maxHeight: .infinity, alignment: .bottom)
                node
                    .position(x: proxy.size.width / 2, y: center)
            }
            .frame(width: proxy.size.width)
        }
    }

    private func dot(_ entry: HALogbookListEntry) -> some View {
        Circle()
            .fill(entry.isUnavailable ? Color.clear : entry.color)
            .overlay(Circle().strokeBorder(entry.isUnavailable ? Color.haDisabled : .clear, lineWidth: 2))
            .frame(width: 10, height: 10)
    }

    private func node(_ entry: HALogbookListEntry) -> some View {
        let shape = RoundedRectangle(cornerRadius: entry.isRun ? 8 : 18)
        return ZStack {
            shape.fill(FrontendColors.cardBackgroundColor.color)
            shape.fill(entry.color.opacity(0.18))
            if let icon = entry.icon {
                MaterialDesignIconsImage(icon: icon, size: 24)
                    .foregroundStyle(entry.color)
            }
        }
        .frame(width: 36, height: 36)
        .overlay(alignment: .topTrailing) {
            if entry.isUnavailable {
                Circle()
                    .fill(Color.orange)
                    .overlay(Circle().strokeBorder(FrontendColors.cardBackgroundColor.color, lineWidth: 1.5))
                    .frame(width: 9, height: 9)
            }
        }
    }
}

private let sampleDays = [
    HALogbookListDay(id: "today", title: "Today · December 18, 2026", entries: [
        HALogbookListEntry(
            id: "1",
            subject: "Kitchen light",
            value: "On",
            context: "Kitchen ▸ Ceiling",
            cause: .init(phrase: "By automation: ", name: "Evening lights"),
            time: "12:03:15 PM",
            color: .orange,
            icon: .lightbulbIcon
        ),
        HALogbookListEntry(
            id: "2",
            subject: "Notify on start",
            value: "Triggered",
            cause: .init(phrase: "Home Assistant starting"),
            time: "11:58:02 AM",
            color: .blue,
            icon: .robotIcon,
            isRun: true
        ),
        HALogbookListEntry(
            id: "3",
            subject: "Front door",
            value: "Unavailable",
            time: "11:12:40 AM",
            color: .gray,
            isUnavailable: true
        ),
    ]),
]

#Preview("Phone") {
    ScrollView {
        HALogbookList(days: sampleDays) { _ in }
    }
}

#Preview("Wide") {
    ScrollView {
        HALogbookList(days: sampleDays) { _ in }
    }
    .environment(\.horizontalSizeClass, .regular)
}

extension HALogbookList: FrontendComponent {
    public static var frontendComponentName: String { "ha-logbook-renderer" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
