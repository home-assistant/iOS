import HADashboardUIKit
import SwiftUI

/// A card of a Cloud page as the frontend lays its `ha-card`s out: a title with what sits at its
/// end (a switch, a help button), the card's content, and its actions along the bottom. In a form page
/// of the system's look it is a section of the page's list.
struct DashboardCloudCard<Accessory: View, Content: View, Actions: View>: View {
    @Environment(\.haComponentStyle) private var style
    private let title: String?
    private let accessory: Accessory
    private let content: Content
    private let actions: Actions

    init(
        title: String? = nil,
        @ViewBuilder accessory: () -> Accessory,
        @ViewBuilder content: () -> Content,
        @ViewBuilder actions: () -> Actions
    ) {
        self.title = title
        self.accessory = accessory()
        self.content = content()
        self.actions = actions()
    }

    var body: some View {
        if style == .platformRow {
            section
        } else {
            card
        }
    }

    private var section: some View {
        Section {
            if Accessory.self != EmptyView.self {
                HStack(spacing: DesignSystem.Spaces.one) {
                    Text(title ?? "")
                        .frame(maxWidth: .infinity, alignment: .leading)
                    accessory
                }
            }
            content
            // A row each.
            actions
        } header: {
            if let title, Accessory.self == EmptyView.self {
                Text(title)
            }
        }
    }

    private var card: some View {
        HACard {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                if title != nil || Accessory.self != EmptyView.self {
                    HStack(alignment: .center, spacing: DesignSystem.Spaces.one) {
                        Text(title ?? "")
                            .font(DesignSystem.Font.title2)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityAddTraits(.isHeader)
                        accessory
                    }
                }
                content
                if Actions.self != EmptyView.self {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        Spacer(minLength: .zero)
                        actions
                    }
                }
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

extension DashboardCloudCard where Accessory == EmptyView {
    /// A card with nothing at the end of its title.
    init(title: String? = nil, @ViewBuilder content: () -> Content, @ViewBuilder actions: () -> Actions) {
        self.init(title: title, accessory: { EmptyView() }, content: content, actions: actions)
    }
}

extension DashboardCloudCard where Actions == EmptyView {
    /// A card with no actions.
    init(title: String? = nil, @ViewBuilder accessory: () -> Accessory, @ViewBuilder content: () -> Content) {
        self.init(title: title, accessory: accessory, content: content, actions: { EmptyView() })
    }
}

extension DashboardCloudCard where Accessory == EmptyView, Actions == EmptyView {
    /// A card with only a title and its content.
    init(title: String? = nil, @ViewBuilder content: () -> Content) {
        self.init(title: title, accessory: { EmptyView() }, content: content, actions: { EmptyView() })
    }
}

#Preview {
    DashboardCloudCard(title: "Remote access") {
        Toggle("", isOn: .constant(true))
            .labelsHidden()
    } content: {
        Text(verbatim: "Home Assistant Link provides secure remote access to your instance.")
            .foregroundStyle(.secondary)
    } actions: {
        Button("Learn how it works") {}
            .buttonStyle(.haCompact(.brand, appearance: .plain))
    }
    .padding()
}
