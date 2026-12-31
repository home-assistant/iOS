#if os(tvOS)
import SFSafeSymbols
import SwiftUI

/// A setting of an entity that is one of several, and the menu to pick another from.
struct TVEntityChoiceView: View {
    @EnvironmentObject private var context: DashboardContext

    let label: String
    let icon: MaterialDesignIcons
    let options: [TVEntityControl.Option]
    let entityId: String

    var body: some View {
        let chosen = options.first(where: \.isOn)?.label
        Menu {
            ForEach(options, id: \.label) { option in
                Button {
                    context.run(option.call, entityId: entityId)
                } label: {
                    if option.isOn {
                        Label(option.label, systemSymbol: .checkmark)
                    } else {
                        Text(option.label)
                    }
                }
            }
        } label: {
            HStack(spacing: 22) {
                TVCardIcon(icon: icon, size: 38)
                TVCardText(text: label)
                    .font(.system(size: 29, weight: .medium))
                Spacer(minLength: 12)
                if let chosen {
                    TVCardText(text: chosen, isSecondary: true)
                        .font(.system(size: 29))
                }
                TVCardIcon(icon: .unfoldMoreHorizontalIcon, size: 32)
                    .opacity(0.6)
            }
            .lineLimit(1)
            .padding(.horizontal, 28)
            .frame(maxWidth: .infinity, minHeight: 88)
        }
        .buttonStyle(TVCardButtonStyle())
        .accessibilityLabel(label)
        .accessibilityValue(chosen ?? "")
    }
}

#Preview {
    TVEntityChoiceView(
        label: "Effect",
        icon: .creationIcon,
        options: [.init(label: "Rainbow", call: .init(domain: .light, service: .turnOn), isOn: true)],
        entityId: "light.ceiling"
    )
    .padding(80)
    .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
