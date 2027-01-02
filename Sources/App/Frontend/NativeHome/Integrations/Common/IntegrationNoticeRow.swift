import HADashboardPanelsKit
import SwiftUI

/// Something to know, or that went wrong, on a row of a system's list (the frontend's `ha-alert`).
struct IntegrationNoticeRow: View {
    enum Kind {
        case info
        case error

        var icon: MaterialDesignIcons {
            switch self {
            case .info: .informationOutlineIcon
            case .error: .alertCircleOutlineIcon
            }
        }

        var color: Color {
            switch self {
            case .info: .haPrimary
            case .error: .haErrorColor
            }
        }
    }

    private let text: String
    private let kind: Kind

    init(_ text: String, kind: Kind) {
        self.text = text
        self.kind = kind
    }

    var body: some View {
        Label {
            Text(text)
                .haTextStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            MaterialDesignIconsImage(icon: kind.icon, size: 24)
                .foregroundStyle(kind.color)
                .accessibilityHidden(true)
        }
        .haThemedFont()
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HAInsetList {
        IntegrationNoticeRow("The device type could not be identified.", kind: .info)
        IntegrationNoticeRow("Could not load LoRaWAN connections.", kind: .error)
    }
}
