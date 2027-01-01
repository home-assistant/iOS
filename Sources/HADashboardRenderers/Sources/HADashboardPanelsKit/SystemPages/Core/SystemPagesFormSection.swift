import HADashboardUIKit
import SwiftUI

/// A card of a settings form (`ha-card` with its header), drawn the way a grouped list's section
/// is: its title over a rounded box that holds the fields in a column. In a form page of the system's
/// look it is a section of the page's list.
struct SystemPagesFormSection<Content: View>: View {
    @Environment(\.haComponentStyle) private var style
    @Environment(\.haRadii) private var radii

    private let title: String?
    private let content: Content

    init(_ title: String? = nil, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        if style == .platformRow {
            Section {
                content
            } header: {
                if let title {
                    Text(title)
                }
            }
        } else {
            card
        }
    }

    private var card: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            if let title {
                Text(title)
                    .haFont(.headline)
                    .padding(.horizontal, DesignSystem.Spaces.one)
            }
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                content
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                HAInsetListFill.card,
                in: RoundedRectangle(cornerRadius: radii(16), style: .continuous)
            )
        }
    }
}

#Preview {
    ScrollView {
        SystemPagesFormSection("Home name") {
            Text("Home")
        }
        .padding()
    }
    .haInsetListPage()
}
