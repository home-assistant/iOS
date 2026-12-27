import SFSafeSymbols
import Shared
import SwiftUI

/// Row content used by the on-watch configuration screens (the add picker and the edit-mode list).
/// It renders a `MagicItem` the same way the home rows do (icon + name) and can show an
/// optional context subtitle underneath (e.g. `Area • Device`) to mirror the iOS entity picker. It's
/// pure content with no tap handling, so callers wrap it in a `Button` or `NavigationLink`.
struct WatchConfigItemRow: View {
    let item: MagicItem
    let itemInfo: MagicItem.Info
    var subtitle: String? = nil
    var trailingSymbol: SFSymbol? = nil

    var body: some View {
        WatchHomeItemLabel(
            name: item.name(info: itemInfo),
            subtitle: subtitle,
            textColor: textColor,
            icon: { icon },
            accessory: {
                if let trailingSymbol {
                    Image(systemSymbol: trailingSymbol)
                        .foregroundStyle(.secondary)
                }
            }
        )
    }

    /// Mirrors the home rows: a folder keeps the color it was given, an Assist item falls back to the
    /// app's tint, and anything else shows a color only when the user picked one.
    private var iconColor: UIColor {
        if item.type == .folder {
            return itemInfo.customization?.iconColor.map { UIColor(hex: $0) } ?? .white
        }
        if let hex = itemInfo.customization?.customIconColor {
            return .init(hex: hex)
        }
        return item.isAssist ? .haPrimary : .white
    }

    private var textColor: Color {
        if let hex = itemInfo.customization?.textColor {
            .init(uiColor: .init(hex: hex))
        } else {
            .white
        }
    }

    private var icon: some View {
        Image(uiImage: item.icon(info: itemInfo).image(
            ofSize: .init(width: 22, height: 22),
            color: iconColor
        ))
        .foregroundStyle(Color(uiColor: iconColor))
        .padding()
        .watchRowIconContainer(color: iconColor, showsCircle: false)
    }
}

/// Up/down reorder arrows shown on the trailing edge of a row while editing. Drag-to-reorder is
/// unreliable on watchOS, so these give an explicit way to move a row one position at a time.
struct WatchReorderControls: View {
    let upDisabled: Bool
    let downDisabled: Bool
    let onUp: () -> Void
    let onDown: () -> Void

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            control(symbol: .chevronUp, disabled: upDisabled, action: onUp)
            control(symbol: .chevronDown, disabled: downDisabled, action: onDown)
        }
        .font(.body.weight(.bold))
    }

    private func control(symbol: SFSymbol, disabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemSymbol: symbol)
                .frame(maxWidth: .infinity, minHeight: 30)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .foregroundStyle(disabled ? Color.secondary.opacity(0.4) : Color.white)
        .disabled(disabled)
    }
}

extension View {
    /// The platter of the home items (`watchHomeItemRowStyle(tint:)`) as a list-row background, for the rows
    /// of the watch configuration that hold several controls.
    func watchConfigRowBackground() -> some View {
        listRowBackground(Color.white.opacity(0.14).cornerRadius(DesignSystem.CornerRadius.two))
    }
}
