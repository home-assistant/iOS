import SFSafeSymbols
import Shared
import SwiftUI

struct DashboardPreviewView: View {
    let preview: DashboardPreviewStore.Preview
    var deadline: Date = Current.date().addingTimeInterval(5)
    var launchSplash = LaunchSplashOverlayState.shared
    let dismiss: () -> Void
    @Environment(\.accessibilityVoiceOverEnabled) private var voiceOver

    @ViewBuilder
    private var timestamp: some View {
        Text(L10n.DashboardPreview.label)
            .fontWeight(.semibold)
        Text(preview.savedAt, format: .dateTime.day().month().hour().minute())
            .monospacedDigit()
    }

    var body: some View {
        GeometryReader { proxy in
            let insets = proxy.safeAreaInsets
            let window = CGSize(
                width: proxy.size.width + insets.leading + insets.trailing,
                height: proxy.size.height + insets.top + insets.bottom
            )
            // SwiftUI can lay out the new window before UIKit reports its size.
            let expiry = min(deadline, preview.expiresAt)
            if !voiceOver, preview.matches(window), expiry > Current.date() {
                ZStack(alignment: .bottom) {
                    Color(uiColor: .systemBackground)
                    Image(uiImage: preview.image)
                        .resizable()
                        .scaledToFit()
                        .accessibilityHidden(true)
                }
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: dismiss)
                .overlay(alignment: .topTrailing) {
                    Button(action: dismiss) {
                        HStack(spacing: 6) {
                            Image(systemSymbol: .clock)
                            ViewThatFits(in: .horizontal) {
                                HStack(spacing: 6) { timestamp }
                                VStack(spacing: 2) { timestamp }
                                    .multilineTextAlignment(.center)
                            }
                            Image(systemSymbol: .xmark)
                        }
                        .font(.caption)
                        .foregroundStyle(.primary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background {
                            RoundedRectangle(cornerRadius: 18, style: .continuous)
                                .fill(Color(uiColor: .secondarySystemBackground))
                                .shadow(color: .black.opacity(0.18), radius: 3, y: 1)
                        }
                        .frame(minHeight: 44)
                    }
                    .buttonStyle(.plain)
                    .accessibilityHint(Text(L10n.DashboardPreview.dismiss))
                    .padding(.horizontal, 8)
                    .padding(.top, 4)
                }
                .onAppear {
                    // Finish in the same frame so the splash logo never fades over the cards.
                    launchSplash.fadeOut()
                    launchSplash.finish()
                }
                .task(id: expiry) {
                    let seconds = max(0, expiry.timeIntervalSince(Current.date()))
                    try? await Task.sleep(for: .seconds(seconds))
                    if !Task.isCancelled { dismiss() }
                }
            }
        }
    }
}

#Preview {
    let size = CGSize(width: 390, height: 844)
    let image = UIGraphicsImageRenderer(size: size).image { context in
        UIColor.systemGroupedBackground.setFill()
        context.fill(CGRect(origin: .zero, size: size))
    }
    return DashboardPreviewView(preview: .init(image: image, savedAt: Date(), windowSize: size), dismiss: {})
        .frame(width: size.width, height: size.height)
}
