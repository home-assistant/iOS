#if !os(watchOS)
import HAIconic
import SwiftUI

/// The details of one entry of the activity: what it is about, from what state to what (or what
/// was said), when, and what happened that led to it. The SwiftUI counterpart of the body of the
/// frontend's `dialog-logbook-detail`.
public struct HALogbookDetails: View {
    /// What the entry is about.
    public struct Subject {
        public let name: String
        public let context: String?
        public let icon: MaterialDesignIcons
        public let isTappable: Bool

        public init(name: String, context: String?, icon: MaterialDesignIcons, isTappable: Bool) {
            self.name = name
            self.context = context
            self.icon = icon
            self.isTappable = isTappable
        }
    }

    /// What the entry says: a state it went into, from the one before when it differs, or a message.
    public enum Change {
        case state(old: String?, new: String)
        case event(String)
    }

    /// The labels of the facts and of the group under them.
    public struct Labels {
        public let state: String
        public let event: String
        public let time: String
        public let whatHappened: String
        public let noCause: String
        public let failed: String

        public init(state: String, event: String, time: String, whatHappened: String, noCause: String, failed: String) {
            self.state = state
            self.event = event
            self.time = time
            self.whatHappened = whatHappened
            self.noCause = noCause
            self.failed = failed
        }
    }

    private let subject: Subject
    private let change: Change?
    private let time: String
    private let relativeTime: String
    /// `nil` while it is being read.
    private let chain: [HALogbookChainItem]?
    private let hasFailed: Bool
    private let labels: Labels
    private let onOpenSubject: () -> Void
    private let onOpenStep: (HALogbookChainItem) -> Void

    /// - Parameter chain: what led to it, cause first; a single step, or none, says no cause was
    ///   recorded.
    public init(
        subject: Subject,
        change: Change?,
        time: String,
        relativeTime: String,
        chain: [HALogbookChainItem]?,
        hasFailed: Bool,
        labels: Labels,
        onOpenSubject: @escaping () -> Void,
        onOpenStep: @escaping (HALogbookChainItem) -> Void
    ) {
        self.subject = subject
        self.change = change
        self.time = time
        self.relativeTime = relativeTime
        self.chain = chain
        self.hasFailed = hasFailed
        self.labels = labels
        self.onOpenSubject = onOpenSubject
        self.onOpenStep = onOpenStep
    }

    public var body: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            HAGroupedList {
                subjectRow
                switch change {
                case let .state(old, new):
                    HAListItemValue(label: labels.state) {
                        stateText(old: old, new: new)
                    }
                case let .event(text):
                    HAListItemValue(label: labels.event) {
                        Text(text)
                    }
                case nil:
                    EmptyView()
                }
                HAListItemValue(label: labels.time) {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(time)
                            .monospacedDigit()
                        Text(relativeTime)
                            .font(.system(size: 12))
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                    }
                }
            }
            if hasFailed {
                HAAlertView(labels.failed, alertType: .warning)
            }
            HAGroupedList(header: labels.whatHappened) {
                if let chain {
                    if chain.count > 1 {
                        HALogbookChain(items: chain, onOpen: onOpenStep)
                    } else {
                        Text(labels.noCause)
                            .font(.system(size: 14))
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                            .padding(DesignSystem.Spaces.oneAndHalf)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.haCardBackground)
                    }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, minHeight: 114)
                        .background(Color.haCardBackground)
                }
            }
        }
    }

    @ViewBuilder private var subjectRow: some View {
        let row = HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            MaterialDesignIconsImage(icon: subject.icon, size: 24)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .frame(width: 32)
            VStack(alignment: .leading, spacing: 2) {
                Text(subject.name)
                    .font(.system(size: 14, weight: .medium))
                if let context = subject.context {
                    Text(context)
                        .font(.system(size: 12))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
            }
            Spacer(minLength: .zero)
        }
        .frame(minHeight: 56)
        if subject.isTappable {
            HAListItemButton(action: onOpenSubject) {
                row
            } start: {
                EmptyView()
            } end: {
                MaterialDesignIconsImage(icon: .chevronRightIcon, size: 24)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
        } else {
            row
                .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                .background(Color.haCardBackground)
        }
    }

    /// `old → new`, the new one in medium weight.
    private func stateText(old: String?, new: String) -> Text {
        let newText = Text(new).fontWeight(.medium)
        guard let old else {
            return newText
        }
        return Text(old).foregroundColor(Color(uiColor: .secondaryLabel))
            + Text(" → ").foregroundColor(Color.haDisabled) + newText
    }
}

#Preview {
    ScrollView {
        HALogbookDetails(
            subject: .init(name: "Kitchen light", context: "Kitchen ▸ Ceiling", icon: .lightbulbIcon, isTappable: true),
            change: .state(old: "Off", new: "On"),
            time: "December 18, 2026 at 6:00:01 PM",
            relativeTime: "2 minutes ago",
            chain: [
                HALogbookChainItem(
                    id: "1",
                    name: "Evening lights",
                    value: "Triggered",
                    color: .cyan,
                    icon: .robotIcon,
                    isRun: true
                ),
                HALogbookChainItem(id: "2", name: "Kitchen light", value: "On", color: .orange, icon: .lightbulbIcon),
            ],
            hasFailed: false,
            labels: .init(
                state: "State", event: "Event", time: "Time", whatHappened: "What happened",
                noCause: "No cause was recorded for this activity.", failed: "Could not load activity"
            ),
            onOpenSubject: {},
            onOpenStep: { _ in }
        )
        .padding()
    }
}

extension HALogbookDetails: FrontendComponent {
    public static var frontendComponentName: String { "dialog-logbook-detail" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
