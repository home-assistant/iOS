import SFSafeSymbols
import Shared
import SwiftUI

/// Shown before Native Home is switched on, in the style of the What's New screen: what the experiment
/// leaves out, then a button that turns it on and one that leaves it off.
struct NativeHomeWarningView: View {
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.five) {
                    Text(L10n.Settings.AppLabs.NativeHome.Warning.title)
                        .font(.title.bold())
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .accessibilityAddTraits(.isHeader)

                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.four) {
                        ForEach(NativeHomeWarningPoint.allCases) { point in
                            HStack(alignment: .center, spacing: DesignSystem.Spaces.two) {
                                WhatsNewIconView(icon: point.icon, color: .haPrimary)
                                    .frame(width: 46, height: 46)
                                    .accessibilityHidden(true)

                                VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                                    Text(point.title)
                                        .font(.headline)
                                        .foregroundStyle(.primary)
                                        .fixedSize(horizontal: false, vertical: true)

                                    Text(point.body)
                                        .font(.body)
                                        .foregroundStyle(.secondary)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityElement(children: .combine)
                        }
                    }
                }
                .padding(.horizontal, DesignSystem.Spaces.four)
                .padding(.top, DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .center)
            }
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        onCancel()
                    }
                }
            }
            .safeAreaInset(edge: .bottom) {
                VStack(spacing: DesignSystem.Spaces.two) {
                    Button {
                        onConfirm()
                    } label: {
                        Text(L10n.Settings.AppLabs.NativeHome.Warning.confirm)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.primaryButton)

                    Button {
                        onCancel()
                    } label: {
                        Text(L10n.cancelLabel)
                    }
                    .buttonStyle(.secondaryButton)
                }
                .padding([.horizontal, .bottom])
            }
        }
        .navigationViewStyle(.stack)
    }
}

#Preview {
    NativeHomeWarningView(onConfirm: {}, onCancel: {})
}
