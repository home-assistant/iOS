#if os(tvOS)
import SwiftUI

/// A value of an entity that is moved in steps: what it is, how much, and where that is between its ends.
struct TVEntityStepperView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.dashboardTheme) private var theme
    @Environment(\.tvDashboardStrings) private var strings

    let label: String
    let stepper: TVEntityControl.Stepper
    let entityId: String
    let tint: Color

    var body: some View {
        HStack(spacing: 32) {
            button(.minusIcon, strings.decrease, stepper.decrease)
            VStack(spacing: 16) {
                HStack(alignment: .firstTextBaseline) {
                    Text(label)
                        .font(.system(size: 27, weight: .medium))
                        .foregroundStyle(theme.color(.secondaryText))
                    Spacer(minLength: 12)
                    Text(stepper.value)
                        .font(.system(size: 38, weight: .semibold).monospacedDigit())
                        .foregroundStyle(theme.color(.primaryText))
                        .contentTransition(.numericText())
                }
                if let fraction = stepper.fraction {
                    GeometryReader { proxy in
                        Capsule()
                            .fill(theme.color(.primaryText).opacity(0.14))
                            .overlay(alignment: .leading) {
                                Capsule()
                                    .fill(tint)
                                    .frame(width: max(proxy.size.width * fraction, proxy.size.height))
                            }
                    }
                    .frame(height: 16)
                }
            }
            .frame(maxWidth: .infinity)
            .accessibilityElement(children: .combine)
            button(.plusIcon, strings.increase, stepper.increase)
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.25), value: stepper.fraction)
        .focusSection()
    }

    private func button(_ icon: MaterialDesignIcons, _ name: String, _ call: TVEntityControl.Call?) -> some View {
        TVRoundButton(icon: icon, label: "\(label), \(name)", size: 88, showsLabel: false, isDimmed: call == nil) {
            if let call {
                context.run(call, entityId: entityId)
            }
        }
    }
}

#Preview {
    TVEntityStepperView(
        label: "Brightness",
        stepper: .init(value: "60%", fraction: 0.6, decrease: nil, increase: nil),
        entityId: "light.ceiling",
        tint: .yellow
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
