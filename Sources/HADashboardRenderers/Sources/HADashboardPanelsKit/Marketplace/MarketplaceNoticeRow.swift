import HADashboardUIKit
import SwiftUI

/// Something to know, or that went wrong, on a row of a list.
struct MarketplaceNoticeRow: View {
    enum Kind {
        case info
        case warning
        case error

        var icon: MaterialDesignIcons {
            switch self {
            case .info: .informationOutlineIcon
            case .warning: .alertOutlineIcon
            case .error: .alertCircleOutlineIcon
            }
        }

        var color: Color {
            switch self {
            case .info: .haPrimary
            case .warning: .haWarningColor
            case .error: .haErrorColor
            }
        }
    }

    private let title: String?
    private let text: String
    private let kind: Kind

    init(_ text: String, title: String? = nil, kind: Kind) {
        self.text = text
        self.title = title
        self.kind = kind
    }

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                if let title {
                    Text(title)
                        .haFont(.body.weight(.semibold))
                }
                Text(text)
                    .haFont(title == nil ? .body : .subheadline)
            }
            .haTextStyle(.primary)
            .fixedSize(horizontal: false, vertical: true)
        } icon: {
            MaterialDesignIconsImage(icon: kind.icon, size: 24)
                .foregroundStyle(kind.color)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HAInsetList {
        MarketplaceNoticeRow("GitHub answers no more requests for now.", kind: .error)
        MarketplaceNoticeRow("It is made by someone in the community.", title: "At your own risk", kind: .warning)
        MarketplaceNoticeRow("The type could not be told.", kind: .info)
    }
}
