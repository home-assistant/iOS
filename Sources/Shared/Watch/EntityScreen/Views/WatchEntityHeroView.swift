import SwiftUI

/// What a screen says, as large as the screen allows: an icon, the value, and one line under it.
struct WatchEntityHeroView: View {
    let fill: WatchEntityFill
    /// The screen's width over the width the sizes were drawn for, so smaller watches fit the same.
    let scale: CGFloat

    /// Whether the value is one number, which is drawn larger than a word: "43", "21.5", "52:34".
    /// A version or a time with hours is read like a word.
    static func isNumber(_ value: String) -> Bool {
        let separators = value.filter { !$0.isNumber }
        return value.first?.isNumber == true && value.last?.isNumber == true && separators.count <= 1
    }

    private var isNumber: Bool {
        Self.isNumber(fill.value)
    }

    private var valueSize: CGFloat {
        if isNumber {
            return fill.value.count <= 4 ? 84 : 66
        }
        return fill.value.count <= 4 ? 64 : (fill.value.count <= 7 ? 52 : 44)
    }

    var body: some View {
        VStack(spacing: -3 * scale) {
            if let initials = fill.initials {
                Text(verbatim: initials)
                    .font(.system(size: 24 * scale, weight: .semibold))
                    .frame(width: 46 * scale, height: 46 * scale)
                    .background(.black.opacity(0.18), in: Circle())
                    // An icon has this much air around its drawing; the circle fills its frame.
                    .padding(.top, 8 * scale)
                    .padding(.bottom, 4 * scale)
            } else if let icon = fill.icon {
                WatchEntityIcon(icon: icon, size: 46 * scale)
            }
            if let label = fill.label {
                Text(verbatim: label)
                    .font(.system(size: 17 * scale, weight: .medium))
                    .opacity(0.85)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .padding(.top, 2 * scale)
            }
            HStack(alignment: .firstTextBaseline, spacing: 2 * scale) {
                Text(verbatim: fill.value)
                    .font(.system(size: valueSize * scale, weight: .medium))
                    .tracking(isNumber ? -2 : -0.5)
                if let unit = fill.unit {
                    Text(verbatim: unit)
                        .font(.system(size: 30 * scale, weight: .medium))
                        .opacity(0.5)
                }
            }
            .lineLimit(1)
            .minimumScaleFactor(0.35)
            .padding(.vertical, isNumber ? -8 * scale : 0)
            if let warning = fill.warning {
                Label {
                    Text(verbatim: warning)
                } icon: {
                    Image(systemSymbol: .exclamationmarkTriangleFill)
                }
                .font(.system(size: 14 * scale, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.top, 4 * scale)
            } else if let caption = fill.caption {
                HStack(spacing: 2 * scale) {
                    if let icon = fill.captionIcon {
                        WatchEntityIcon(icon: icon, size: 18 * scale)
                    }
                    Text(verbatim: caption)
                }
                .font(.system(size: 17 * scale, weight: .medium))
                .opacity(0.78)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            }
        }
        .padding(.horizontal, 10 * scale)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    WatchEntityHeroView(fill: .init(icon: .lightbulbIcon, value: "43", unit: "%"), scale: 1)
        .foregroundStyle(.white)
        .frame(width: 208, height: 248)
        .background(.black)
}
