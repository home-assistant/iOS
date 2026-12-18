#if !os(watchOS)
import HAIconic
import SwiftUI

/// What led to an entry of the activity, cause first and effect last, each step over a small
/// caret to the next. The SwiftUI counterpart of the frontend's `ha-logbook-chain`, inside the
/// "What happened" group of its activity details.
public struct HALogbookChain: View {
    private let items: [HALogbookChainItem]
    private let onOpen: (HALogbookChainItem) -> Void

    private static let nodeSize: CGFloat = 32

    public init(items: [HALogbookChainItem], onOpen: @escaping (HALogbookChainItem) -> Void) {
        self.items = items
        self.onOpen = onOpen
    }

    public var body: some View {
        VStack(spacing: .zero) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                if index > 0 {
                    caret
                }
                Button {
                    onOpen(item)
                } label: {
                    row(item)
                }
                .buttonStyle(.plain)
                .disabled(!item.isTappable)
            }
        }
        .frame(maxWidth: .infinity)
        .background(Color.haCardBackground)
    }

    private func row(_ item: HALogbookChainItem) -> some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            node(item)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
                if let secondary = item.secondary {
                    Text(secondary)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .lineLimit(1)
                }
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            VStack(alignment: .trailing, spacing: 2) {
                if let value = item.value {
                    Text(value)
                        .font(.system(size: 14))
                }
                if let time = item.time {
                    Text(time)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .monospacedDigit()
                }
            }
            if item.isTappable {
                MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .accessibilityHidden(true)
            }
        }
        .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
        .padding(.vertical, DesignSystem.Spaces.one)
        .frame(minHeight: 56)
        .contentShape(Rectangle())
    }

    private func node(_ item: HALogbookChainItem) -> some View {
        let shape = RoundedRectangle(cornerRadius: item.isRun ? 8 : Self.nodeSize / 2)
        return ZStack {
            if let initials = item.initials {
                Circle().fill(Color.haPrimary.opacity(0.3))
                Text(initials)
                    .font(.system(size: 14, weight: .medium))
            } else {
                shape.fill(Color.haCardBackground)
                shape.fill(item.color.opacity(0.15))
                if let icon = item.icon {
                    MaterialDesignIconsImage(icon: icon, size: 18)
                        .foregroundStyle(item.color)
                }
            }
        }
        .frame(width: Self.nodeSize, height: Self.nodeSize)
    }

    /// The small caret pointing down from one step to the next, under the nodes.
    private var caret: some View {
        HStack {
            Path { path in
                path.move(to: .zero)
                path.addLine(to: CGPoint(x: 10, y: 0))
                path.addLine(to: CGPoint(x: 5, y: 6))
                path.closeSubpath()
            }
            .fill(Color.haDivider)
            .frame(width: 10, height: 6)
            .padding(.leading, DesignSystem.Spaces.oneAndHalf + Self.nodeSize / 2 - 5)
            Spacer()
        }
    }
}

#Preview {
    HAGroupedList(header: "What happened") {
        HALogbookChain(items: [
            HALogbookChainItem(id: "1", name: "Bruno", color: .blue, initials: "B"),
            HALogbookChainItem(
                id: "2",
                name: "Evening lights",
                value: "Triggered",
                time: "6:00:00.120 PM",
                color: .cyan,
                icon: .robotIcon,
                isRun: true,
                isTappable: true
            ),
            HALogbookChainItem(
                id: "3",
                name: "Kitchen light",
                secondary: "Kitchen",
                value: "On",
                time: "6:00:00.420 PM",
                color: .orange,
                icon: .lightbulbIcon,
                isTappable: true
            ),
        ]) { _ in }
    }
    .padding()
}

extension HALogbookChain: FrontendComponent {
    public static var frontendComponentName: String { "ha-logbook-chain" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
