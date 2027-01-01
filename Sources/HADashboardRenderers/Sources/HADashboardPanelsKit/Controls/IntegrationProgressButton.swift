import HADashboardUIKit
import SwiftUI

/// A small button that shows how what it started went (`ha-progress-button` at size `s`): its
/// title, a spinner while the work runs, then a check or a warning for a moment. The caller owns
/// the state and clears a result when it has been seen.
public struct IntegrationProgressButton: View {
    private let title: String
    private let icon: MaterialDesignIcons?
    private let state: HAProgressButtonState
    private let isPlain: Bool
    private let action: () -> Void

    /// - Parameter isPlain: the frontend's `appearance="plain"`: no fill.
    public init(
        _ title: String,
        icon: MaterialDesignIcons? = nil,
        state: HAProgressButtonState = .idle,
        isPlain: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.state = state
        self.isPlain = isPlain
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: DesignSystem.Spaces.half) {
                switch state {
                case .idle:
                    if let icon {
                        MaterialDesignIconsImage(icon: icon, size: 18)
                    }
                case .inProgress:
                    ProgressView()
                        .controlSize(.small)
                case .success:
                    MaterialDesignIconsImage(icon: .checkIcon, size: 18)
                case .failure:
                    MaterialDesignIconsImage(icon: .alertOctagramIcon, size: 18)
                }
                Text(title)
            }
        }
        .buttonStyle(.haCompact(state == .failure ? .danger : .brand, appearance: isPlain ? .plain : .filled))
        .disabled(state == .inProgress)
    }
}

#Preview {
    VStack(spacing: 12) {
        IntegrationProgressButton("Download", icon: .downloadIcon, isPlain: true) {}
        IntegrationProgressButton("Read attribute", state: .inProgress) {}
        IntegrationProgressButton("Update configuration", state: .success) {}
    }
    .padding()
}
