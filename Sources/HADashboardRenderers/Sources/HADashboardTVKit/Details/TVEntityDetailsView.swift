#if os(tvOS)
import SwiftUI

/// An entity on the whole screen: what it is and what it is doing on one side, what can be done to
/// it on the other.
public struct TVEntityDetailsView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvDashboardStrings) private var strings
    @ObservedObject private var entity: DashboardEntityObservable
    @FocusState private var focusedControl: String?

    private let theme: ResolvedTheme
    private static let controlsWidth: CGFloat = 780

    public init(entity: DashboardEntityObservable, theme: ResolvedTheme) {
        self.entity = entity
        self.theme = theme.onTelevision
    }

    public var body: some View {
        let controls = controls
        let groups = TVEntityControlGroup.groups(of: controls)
        let tint = theme.color(context.presenter.themedColor(entity: entity.entity))
        HStack(spacing: 90) {
            TVEntitySummaryView(entity: entity, fraction: Self.level(of: controls))
                .frame(maxWidth: .infinity)
            if !controls.isEmpty {
                GeometryReader { proxy in
                    ScrollView {
                        VStack(spacing: 44) {
                            ForEach(groups) { group in
                                view(for: group, tint: tint)
                            }
                        }
                        // Room for the focused control to grow.
                        .padding(.horizontal, 30)
                        .padding(.vertical, 60)
                        // In the middle of the screen when they are few, scrolling when they are many.
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                    }
                    .scrollClipDisabled()
                }
                .frame(width: Self.controlsWidth)
                .focusSection()
            }
        }
        .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            ZStack {
                TVDashboardBackground()
                // The colour of what it is doing, spread from where the entity is.
                RadialGradient(
                    colors: [tint.opacity(0.38), tint.opacity(0)],
                    center: controls.isEmpty ? .center : UnitPoint(x: 0.26, y: 0.45),
                    startRadius: 0,
                    endRadius: 1100
                )
                .ignoresSafeArea()
            }
        }
        .environment(\.dashboardTheme, theme)
        // The first is what is done most. Left to itself, focus goes to what is nearest the left.
        .defaultFocus($focusedControl, controls.first?.id)
        .onAppear { focusedControl = controls.first?.id }
    }

    @ViewBuilder private func view(for group: TVEntityControlGroup, tint: Color) -> some View {
        if group.isButtons {
            TVEntityButtonsView(controls: group.controls, entityId: entity.entityId, tint: tint, focus: $focusedControl)
        } else if let control = group.controls.first {
            switch control.kind {
            case let .stepper(stepper):
                TVEntityStepperView(label: control.label, stepper: stepper, entityId: entity.entityId, tint: tint)
            case let .choice(icon, options):
                TVEntityChoiceView(label: control.label, icon: icon, options: options, entityId: entity.entityId)
            case .button:
                EmptyView()
            }
        }
    }

    /// Where the entity's main value is between its ends: a light's brightness, a cover's position.
    static func level(of controls: [TVEntityControl]) -> Double? {
        controls.lazy.compactMap { control in
            if case let .stepper(stepper) = control.kind {
                stepper.fraction
            } else {
                nil
            }
        }.first
    }

    private var controls: [TVEntityControl] {
        guard let state = entity.entity else {
            return []
        }
        return TVEntityControls(presenter: context.presenter, dashboardStrings: context.strings, strings: strings)
            .controls(for: state)
    }
}

#Preview {
    TVEntityDetailsView(
        entity: TVDashboardPreviewFixtures.context.states.observable(for: "light.ceiling"),
        theme: .dark
    )
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
