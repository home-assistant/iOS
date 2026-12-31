#if os(tvOS)
import SwiftUI

/// How long a new timer is for: the usual lengths, one press each, rather than a dial to turn with a
/// remote. A minute can be added to it once it runs.
struct TVTimerPresetsView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dismiss) private var dismiss

    let start: (_ minutes: Int) -> Void

    private static let presets = [1, 3, 5, 10, 15, 20, 30, 45, 60, 90, 120, 180]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 28), count: 4)

    var body: some View {
        VStack(alignment: .leading, spacing: 48) {
            TVCardText(text: context.strings.timerList.addTimer)
                .font(.system(size: 48, weight: .bold))
            LazyVGrid(columns: columns, spacing: 28) {
                ForEach(Self.presets, id: \.self) { minutes in
                    Button {
                        start(minutes)
                        dismiss()
                    } label: {
                        TVCardText(text: TVDurationText.text(Double(minutes) * 60, locale: context.presenter.language))
                            .font(.system(size: 31, weight: .medium))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .frame(maxWidth: .infinity, minHeight: 150)
                    }
                    .buttonStyle(TVCardButtonStyle())
                }
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
        .padding(.vertical, TVDashboardMetrics.verticalMargin)
        .background { TVDashboardBackground() }
    }
}

#Preview {
    TVTimerPresetsView { _ in }
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
