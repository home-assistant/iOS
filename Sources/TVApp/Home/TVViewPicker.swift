import Shared
import SwiftUI

/// The views of a dashboard, side by side at its top: a row that scrolls sideways when there are more
/// than fit, which a segmented control does not.
struct TVViewPicker: View {
    let views: [HADashboardView]
    @Binding var selection: String?

    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 24) {
                ForEach(Array(views.enumerated()), id: \.element.id) { index, view in
                    let isSelected = view.id == selection ?? views.first?.id
                    Button {
                        selection = view.id
                    } label: {
                        Text(view.title ?? view.path ?? "\(index + 1)")
                            .font(.system(size: 29, weight: isSelected ? .bold : .regular))
                            .foregroundStyle(isSelected ? .primary : .secondary)
                    }
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
                }
            }
        }
        .scrollClipDisabled()
        .scrollIndicators(.hidden)
        .focusSection()
        .accessibilityLabel(L10n.TvApp.Home.views)
    }
}

#Preview {
    TVViewPicker(
        views: [["title": "One"], ["title": "Two"]].map { HADashboardParser.view(from: $0) },
        selection: .constant(nil)
    )
}
