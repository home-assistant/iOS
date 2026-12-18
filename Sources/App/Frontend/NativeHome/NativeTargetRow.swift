import HADashboardUI
import Shared
import SwiftUI

/// A row naming something picked as a source: its icon, its name and what it is in, and after it
/// what the caller puts there.
struct NativeTargetRow<Trailing: View>: View {
    let choice: NativeTargetChoice
    @ViewBuilder var trailing: () -> Trailing

    init(choice: NativeTargetChoice, @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }) {
        self.choice = choice
        self.trailing = trailing
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            MaterialDesignIconsImage(icon: choice.icon, size: 24)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
            VStack(alignment: .leading, spacing: 2) {
                Text(choice.name)
                    .font(.system(size: 16))
                    .foregroundStyle(Color(uiColor: .label))
                    .lineLimit(1)
                if let context = choice.context {
                    Text(context)
                        .font(.system(size: 14))
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                        .lineLimit(1)
                }
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            trailing()
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }
}

#Preview {
    NativeTargetRow(choice: NativeTargetChoice(
        item: .entity("light.kitchen"),
        context: NativeHomeViewModel(server: ServerFixture.standard).context
    ))
    .padding()
}
