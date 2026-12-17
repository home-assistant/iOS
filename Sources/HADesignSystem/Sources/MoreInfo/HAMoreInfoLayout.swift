#if !os(watchOS)
import SwiftUI

/// The column every more-info dialog is laid out in: a header at the top, the main controls
/// centred in the room that is left, and whatever sits at the bottom, usually the mode pickers.
///
/// Given more height than it needs (a dialog as tall as the screen), it takes it: the controls
/// stay in the middle and the footer at the bottom, as the frontend's `flex: 1` column does.
///
/// Frontend counterpart: `more-info-control-style.ts`, the stylesheet the more-info controls share
/// for exactly this arrangement.
public struct HAMoreInfoLayout<Header: View, Controls: View, Footer: View>: View {
    private let header: Header
    private let controls: Controls
    private let footer: Footer
    private let hasFooter: Bool

    public init(
        @ViewBuilder header: () -> Header,
        @ViewBuilder controls: () -> Controls,
        @ViewBuilder footer: () -> Footer
    ) {
        self.header = header()
        self.controls = controls()
        self.footer = footer()
        self.hasFooter = Footer.self != EmptyView.self
    }

    public var body: some View {
        VStack(spacing: .zero) {
            header
            VStack(spacing: DesignSystem.Spaces.three) {
                controls
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // `.controls:not(:last-child) { margin-bottom: var(--ha-space-6) }`
            .padding(.bottom, hasFooter ? DesignSystem.Spaces.three : .zero)
            footer
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

public extension HAMoreInfoLayout where Footer == EmptyView {
    init(@ViewBuilder header: () -> Header, @ViewBuilder controls: () -> Controls) {
        self.init(header: header, controls: controls) { EmptyView() }
    }
}

#Preview {
    HAMoreInfoLayout {
        HAMoreInfoStateHeader(state: "On", lastChanged: Date(timeIntervalSinceNow: -120), now: Date())
    } controls: {
        HAControlSwitch(
            isOn: .constant(true),
            vertical: true,
            reversed: true,
            thickness: DesignSystem.StateControl.thickness,
            cornerRadius: DesignSystem.StateControl.cornerRadius
        )
        .frame(height: DesignSystem.StateControl.length)
    }
    .padding()
}

extension HAMoreInfoLayout: FrontendComponent {
    public static var frontendComponentName: String { "more-info-control-style" }
    public static var frontendComponentVersion: String { "2026-10-12" }
}

#endif
