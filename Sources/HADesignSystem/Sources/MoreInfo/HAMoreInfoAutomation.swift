#if !os(watchOS)
import SwiftUI

/// What an automation's details add under its row: when it last ran, and a button to run its
/// actions now. The SwiftUI counterpart of the frontend's `more-info-automation`.
public struct HAMoreInfoAutomation: View {
    private let lastTriggeredLabel: String
    private let lastTriggered: Date?
    private let now: Date
    private let runTitle: String
    private let isUnavailable: Bool
    private let onRun: () -> Void

    private var strings: HADesignSystemEnvironment.Strings { HADesignSystemEnvironment.current.strings }

    /// - Parameter lastTriggered: `nil` for an automation that never ran, which is said.
    public init(
        lastTriggeredLabel: String,
        lastTriggered: Date?,
        now: Date,
        runTitle: String,
        isUnavailable: Bool = false,
        onRun: @escaping () -> Void
    ) {
        self.lastTriggeredLabel = lastTriggeredLabel
        self.lastTriggered = lastTriggered
        self.now = now
        self.runTitle = runTitle
        self.isUnavailable = isUnavailable
        self.onRun = onRun
    }

    public var body: some View {
        VStack(spacing: .zero) {
            // `hr { margin: var(--ha-space-4) 0 }`
            Rectangle()
                .fill(Color.haDivider)
                .frame(height: DesignSystem.Border.Width.default)
                .padding(.vertical, DesignSystem.Spaces.two)
            HStack {
                Text(verbatim: "\(lastTriggeredLabel):")
                Spacer(minLength: DesignSystem.Spaces.one)
                if let lastTriggered {
                    HARelativeTime(date: lastTriggered, now: now)
                } else {
                    Text(strings.never)
                }
            }
            .font(.system(size: 14))
            .foregroundStyle(Color(uiColor: .label))
            .accessibilityElement(children: .combine)
            HAMoreInfoActionRow(actions: [
                HAMoreInfoAction(id: "trigger", title: runTitle, isDisabled: isUnavailable, action: onRun),
            ])
        }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.four) {
        HAMoreInfoAutomation(
            lastTriggeredLabel: "Last triggered",
            lastTriggered: Date(timeIntervalSinceNow: -7200),
            now: Date(),
            runTitle: "Run actions"
        ) {}
        HAMoreInfoAutomation(
            lastTriggeredLabel: "Last triggered",
            lastTriggered: nil,
            now: Date(),
            runTitle: "Run actions"
        ) {}
    }
    .padding()
}

extension HAMoreInfoAutomation: FrontendComponent {
    public static var frontendComponentName: String { "more-info-automation" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
