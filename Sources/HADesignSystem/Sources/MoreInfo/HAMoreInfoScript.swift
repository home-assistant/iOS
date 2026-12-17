#if !os(watchOS)
import HAIconic
import SwiftUI

/// A script's details: whether it is running and when it last did, what it is for, and the two
/// buttons that cancel it and run it. The SwiftUI counterpart of the frontend's
/// `more-info-script`.
///
/// A script that asks for values before it runs has a form for them in the frontend, which is
/// the caller's to put in `fields`.
public struct HAMoreInfoScript<Fields: View>: View {
    private let state: String
    private let lastTriggered: Date?
    private let now: Date
    private let description: String?
    private let queueText: String?
    private let fieldsTitle: String
    private let fieldsNote: String?
    private let cancelTitle: String
    private let runTitle: String
    private let canCancel: Bool
    private let canRun: Bool
    private let onCancel: () -> Void
    private let onRun: () -> Void
    private let fields: Fields
    private let hasFields: Bool

    private var strings: HADesignSystemEnvironment.Strings { HADesignSystemEnvironment.current.strings }

    /// `ha-control-button-group { --control-button-group-thickness: 40px }` on the frontend's
    /// buttons, and the 20-point icon before each one's word.
    private static var buttonHeight: CGFloat { 40 }
    private static var iconSize: CGFloat { 20 }
    private static var queueHeight: CGFloat { 21 }

    /// - Parameters:
    ///   - state: "Idle", "Running…", or how many of it are.
    ///   - lastTriggered: `nil` for a script that never ran, which is said.
    ///   - queueText: How many runs wait behind the one that is going, for a script that queues.
    ///   - fieldsTitle: The heading over `fields`: "Run script".
    ///   - fieldsNote: A small line under `fields`, for what is to be said about them.
    public init(
        state: String,
        lastTriggered: Date?,
        now: Date,
        description: String? = nil,
        queueText: String? = nil,
        fieldsTitle: String = "",
        fieldsNote: String? = nil,
        cancelTitle: String,
        runTitle: String,
        canCancel: Bool,
        canRun: Bool,
        onCancel: @escaping () -> Void,
        onRun: @escaping () -> Void,
        @ViewBuilder fields: () -> Fields
    ) {
        self.state = state
        self.lastTriggered = lastTriggered
        self.now = now
        self.description = description
        self.queueText = queueText
        self.fieldsTitle = fieldsTitle
        self.fieldsNote = fieldsNote
        self.cancelTitle = cancelTitle
        self.runTitle = runTitle
        self.canCancel = canCancel
        self.canRun = canRun
        self.onCancel = onCancel
        self.onRun = onRun
        self.fields = fields()
        self.hasFields = Fields.self != EmptyView.self
    }

    public var body: some View {
        VStack(spacing: .zero) {
            HAMoreInfoStateHeader(
                state: state,
                lastChanged: lastTriggered ?? now,
                now: now,
                changedText: lastTriggered == nil ? strings.never : nil
            )
            if let description, !description.isEmpty {
                Text(description)
                    .font(.system(size: 14))
                    .foregroundStyle(Color(uiColor: .label))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, DesignSystem.Spaces.two)
            }
            // `.queue { height: 21px; margin-bottom: var(--ha-space-4) }`: a line that is there
            // whether or not anything waits.
            Text(queueText ?? " ")
                .font(.system(size: 14))
                .foregroundStyle(Color(uiColor: .secondaryLabel))
                .lineLimit(1)
                .frame(maxWidth: .infinity, minHeight: Self.queueHeight, maxHeight: Self.queueHeight)
                .padding(.bottom, DesignSystem.Spaces.two)
                .accessibilityHidden(queueText == nil)
            if hasFields {
                // `.fields`: a framed box under its title.
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
                    Text(fieldsTitle)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(Color(uiColor: .label))
                    fields
                    if let fieldsNote {
                        Text(fieldsNote)
                            .font(.system(size: 12))
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                    }
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
                .overlay {
                    RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one)
                        .strokeBorder(Color.haDivider, lineWidth: DesignSystem.Border.Width.default)
                }
                .padding(.bottom, DesignSystem.Spaces.two)
            }
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                button(.stopIcon, title: cancelTitle, isEnabled: canCancel, action: onCancel)
                button(.playIcon, title: runTitle, isEnabled: canRun, action: onRun)
            }
        }
    }

    /// `ha-control-button` with an icon before its word.
    private func button(
        _ icon: MaterialDesignIcons,
        title: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.one) {
                MaterialDesignIconsImage(icon: icon, size: Self.iconSize)
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .lineLimit(1)
            }
            .foregroundStyle(isEnabled ? Color(uiColor: .label) : Color.haDisabledText)
            .frame(maxWidth: .infinity, minHeight: Self.buttonHeight, maxHeight: Self.buttonHeight)
            .background(Color.haDisabled.opacity(0.2))
            .clipShape(RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one))
        }
        .buttonStyle(.haControl)
        .disabled(!isEnabled)
    }
}

public extension HAMoreInfoScript where Fields == EmptyView {
    /// A script that asks for nothing before it runs.
    init(
        state: String,
        lastTriggered: Date?,
        now: Date,
        description: String? = nil,
        queueText: String? = nil,
        cancelTitle: String,
        runTitle: String,
        canCancel: Bool,
        canRun: Bool,
        onCancel: @escaping () -> Void,
        onRun: @escaping () -> Void
    ) {
        self.init(
            state: state,
            lastTriggered: lastTriggered,
            now: now,
            description: description,
            queueText: queueText,
            cancelTitle: cancelTitle,
            runTitle: runTitle,
            canCancel: canCancel,
            canRun: canRun,
            onCancel: onCancel,
            onRun: onRun
        ) { EmptyView() }
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.four) {
        HAMoreInfoScript(
            state: "Idle",
            lastTriggered: nil,
            now: Date(),
            cancelTitle: "Cancel",
            runTitle: "Run",
            canCancel: false,
            canRun: true,
            onCancel: {},
            onRun: {}
        )
        HAMoreInfoScript(
            state: "Running…",
            lastTriggered: Date(timeIntervalSinceNow: -30),
            now: Date(),
            description: "Turns everything off for the night.",
            queueText: "2 queued",
            cancelTitle: "Cancel all",
            runTitle: "Run",
            canCancel: true,
            canRun: true,
            onCancel: {},
            onRun: {}
        )
    }
    .padding()
}

extension HAMoreInfoScript: FrontendComponent {
    public static var frontendComponentName: String { "more-info-script" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}
#endif
