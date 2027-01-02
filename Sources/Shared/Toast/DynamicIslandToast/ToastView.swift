import SFSafeSymbols
import SwiftUI

public extension View {
    /// Renders the currently presented `ToastPresenter.shared` toast as a top overlay. Attach once at
    /// the app root. Only a toast with an action takes touches, and only on itself, so the overlay never
    /// blocks the content beneath.
    @ViewBuilder
    func toastOverlay() -> some View {
        if #available(iOS 18, macOS 15, *) {
            modifier(ToastOverlayModifier())
        } else {
            self
        }
    }
}

@available(iOS 18, macOS 15, *)
private struct ToastOverlayModifier: ViewModifier {
    @ObservedObject private var presenter = ToastPresenter.shared

    func body(content: Content) -> some View {
        #if os(macOS)
        // A Mac window has no status bar or Dynamic Island to draw over, so the toast is an overlay
        // inside the window rather than a window of its own.
        content
            .overlay(alignment: .top) { ToastWindowContent() }
        #elseif targetEnvironment(macCatalyst)
        content
            .background(CatalystToastHostInstaller(isPresenting: presenter.toast != nil))
        #else
        content
            .background(ToastWindowInstaller(isPresenting: presenter.toast != nil))
        #endif
    }
}

#if !os(macOS)
@available(iOS 18, macOS 15, *)
private struct ToastWindowInstaller: UIViewRepresentable {
    let isPresenting: Bool

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false
        context.coordinator.setPresenting(isPresenting)
        DispatchQueue.main.async {
            context.coordinator.attach(to: view.window?.windowScene)
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.setPresenting(isPresenting)
        DispatchQueue.main.async {
            context.coordinator.attach(to: uiView.window?.windowScene)
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        /// Long enough for `ToastView`'s dismissal animation to play out before the window goes away.
        private static let hideDelay: TimeInterval = 0.6

        private weak var windowScene: UIWindowScene?
        private var toastWindow: ToastWindow?
        private var hostingController: ToastHostingController?
        private var isPresenting = false
        private var hideWorkItem: DispatchWorkItem?

        func attach(to windowScene: UIWindowScene?) {
            guard let windowScene else { return }
            guard self.windowScene !== windowScene else { return }

            self.windowScene = windowScene

            let hostingController = ToastHostingController(rootView: ToastWindowContent())
            hostingController.view.backgroundColor = .clear
            hostingController.statusBarHiddenWhenIdle = statusBarHidden(in: windowScene)

            let toastWindow = ToastWindow(windowScene: windowScene)
            toastWindow.rootViewController = hostingController
            toastWindow.windowLevel = .alert + 1
            toastWindow.backgroundColor = .clear
            toastWindow.isHidden = !isPresenting

            self.hostingController = hostingController
            self.toastWindow = toastWindow
        }

        /// The topmost visible window owns status-bar appearance for the whole scene, so this one exists
        /// only while a toast does: left visible it would override kiosk mode's "hide status bar" and the
        /// full-screen setting with its own status-bar preference.
        func setPresenting(_ presenting: Bool) {
            hideWorkItem?.cancel()
            hideWorkItem = nil

            guard !presenting else {
                isPresenting = true
                hostingController?.statusBarHiddenWhenIdle = statusBarHidden(in: windowScene)
                toastWindow?.isHidden = false
                hostingController?.setNeedsStatusBarAppearanceUpdate()
                return
            }

            guard isPresenting else { return }

            let hideWorkItem = DispatchWorkItem { [weak self] in
                self?.isPresenting = false
                self?.toastWindow?.isHidden = true
            }
            self.hideWorkItem = hideWorkItem
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.hideDelay, execute: hideWorkItem)
        }

        /// Read while the toast window is off screen, so it reflects what the app itself wants.
        private func statusBarHidden(in windowScene: UIWindowScene?) -> Bool {
            windowScene?.statusBarManager?.isStatusBarHidden ?? false
        }
    }

    /// In compact-width layouts the toast is drawn over the status bar / Dynamic Island, so it hides the
    /// status bar while it shows. In regular-width layouts it sits below the status bar and leaves it
    /// exactly as the app had it.
    private final class ToastHostingController: UIHostingController<ToastWindowContent> {
        var statusBarHiddenWhenIdle = false

        override var prefersStatusBarHidden: Bool {
            traitCollection.horizontalSizeClass == .compact ? true : statusBarHiddenWhenIdle
        }
    }
}

@available(iOS 18, macOS 15, *)
private final class ToastWindow: UIWindow {
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        ToastPresenter.shared.acceptsTouch(at: point) ? super.hitTest(point, with: event) : nil
    }
}
#endif

@available(iOS 18, macOS 15, *)
struct ToastWindowContent: View {
    @ObservedObject private var presenter = ToastPresenter.shared
    /// How far a swipe has pulled a persistent toast up so far.
    @GestureState private var dragOffset: CGFloat = 0

    var body: some View {
        let isPersistent = presenter.toast?.style == .persistent
        ToastView(
            toast: presenter.toast,
            isExpanded: presenter.toast != nil,
            onFrameChange: { presenter.toastFrame = $0 },
            onDismiss: isPersistent ? { presenter.hideCurrent() } : nil,
            // A Mac has no swipe to put the toast away with.
            showsCloseButton: isPersistent && Current.isMac
        )
        .offset(y: min(0, dragOffset))
        .onTapGesture {
            presenter.performAction()
        }
        .gesture(
            DragGesture(minimumDistance: 10)
                .updating($dragOffset) { value, offset, _ in
                    offset = isPersistent ? value.translation.height : 0
                }
                .onEnded { value in
                    guard isPersistent, ToastView.isDismissSwipe(
                        translation: value.translation.height,
                        predictedEndTranslation: value.predictedEndTranslation.height
                    ) else { return }
                    presenter.hideCurrent()
                }
        )
    }
}

// Animation adapted from Kavsoft's SwiftUI Dynamic Island toast:
// https://www.patreon.com/posts/swiftui-dynamic-147414349
@available(iOS 18, macOS 15, *)
public struct ToastView: View {
    @Environment(\.layoutDirection) private var layoutDirection
    /// Areas the system reserves over the toast, such as the camera.
    @State private var reservedRegions: ReservedRegions
    private let readsReservedRegions: Bool

    public let toast: Toast?
    public let isExpanded: Bool
    private let onFrameChange: ((CGRect) -> Void)?
    private let onDismiss: (() -> Void)?
    private let showsCloseButton: Bool

    public init(toast: Toast?, isExpanded: Bool) {
        self.init(toast: toast, isExpanded: isExpanded, onFrameChange: nil)
    }

    /// `onFrameChange` hears where the toast is drawn, in global coordinates, so its window can tell
    /// touches on the toast from touches meant for the app. `onDismiss` puts a persistent toast away,
    /// from VoiceOver and from the close button `showsCloseButton` adds on its top leading corner.
    init(
        toast: Toast?,
        isExpanded: Bool,
        onFrameChange: ((CGRect) -> Void)?,
        onDismiss: (() -> Void)? = nil,
        showsCloseButton: Bool = false
    ) {
        self.toast = toast
        self.isExpanded = isExpanded
        self.onFrameChange = onFrameChange
        self.onDismiss = onDismiss
        self.showsCloseButton = showsCloseButton
        self._reservedRegions = State(initialValue: ReservedRegions())
        self.readsReservedRegions = true
    }

    /// Lays the toast out around `reservedRegions` instead of the areas the screen reserves, to show how it
    /// looks on another device, such as iPhone Duo.
    init(toast: Toast?, isExpanded: Bool, reservedRegions: ReservedRegions) {
        self.toast = toast
        self.isExpanded = isExpanded
        self.onFrameChange = nil
        self.onDismiss = nil
        self.showsCloseButton = false
        self._reservedRegions = State(initialValue: reservedRegions)
        self.readsReservedRegions = false
    }

    /// Whether a swipe that ended with these vertical translations puts a persistent toast away: pulled
    /// up a little, or flicked up, the way an expanded Dynamic Island is.
    static func isDismissSwipe(translation: CGFloat, predictedEndTranslation: CGFloat) -> Bool {
        translation < -30 || predictedEndTranslation < -80
    }

    public var body: some View {
        GeometryReader {
            let isRightToLeft = layoutDirection == .rightToLeft
            let layout = ToastLayout(
                safeAreaSize: $0.size,
                safeAreaInsets: UIEdgeInsets(
                    top: $0.safeAreaInsets.top,
                    left: isRightToLeft ? $0.safeAreaInsets.trailing : $0.safeAreaInsets.leading,
                    bottom: $0.safeAreaInsets.bottom,
                    right: isRightToLeft ? $0.safeAreaInsets.leading : $0.safeAreaInsets.trailing
                ),
                reservedRegions: reservedRegions,
                hasActionLink: toast?.hasActionLink == true
            )
            let frame = isExpanded ? layout.expanded : layout.collapsed
            let hasDynamicIsland = layout.island != .none

            ZStack {
                Group {
                    if #available(iOS 26.0, macOS 26.0, *) {
                        ConcentricRectangle(corners: .concentric(minimum: .fixed(30)), isUniform: true)
                            .fill(.black)
                    } else {
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .fill(.black)
                    }
                }
                .modifier(Rim(isVisible: isExpanded))
                .overlay {
                    ToastContent(layout)
                        /// Keeping the exact expanded size and using the scale to shrink and fit
                        /// Avoids any text wraps and other such things!
                        .frame(width: layout.expanded.width, height: layout.expanded.height)
                        .scaleEffect(
                            x: frame.width / layout.expanded.width,
                            y: frame.height / layout.expanded.height
                        )
                }
                .overlay(alignment: .topLeading) {
                    if showsCloseButton, isExpanded, toast != nil, let onDismiss {
                        Button(action: onDismiss) {
                            Image(systemSymbol: .xmark)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(Color(white: 0.25)))
                                .overlay(Circle().stroke(.white.opacity(0.22), lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(L10n.closeLabel)
                        // Straddles the corner, the way a notification's close button does on macOS.
                        .offset(x: -6, y: -6)
                    }
                }
                .frame(width: frame.width, height: frame.height)
                .onGeometryChange(for: CGRect.self, of: { $0.frame(in: .global) }, action: { frame in
                    onFrameChange?(frame)
                })
                .offset(layout.offset(of: frame, layoutDirection: layoutDirection))
                /// For Non Dynamic Island Based Phones!
                .opacity(hasDynamicIsland ? 1 : (isExpanded ? 1 : 0))
                /// For Dynamic Island Based Phones!
                /// Showing capsule when the effect is active and hiding it when it's not
                .animation(.linear(duration: 0.02).delay(isExpanded ? 0 : 0.28)) { content in
                    content
                        .opacity(hasDynamicIsland ? isExpanded ? 1 : 0 : 1)
                }
                .geometryGroup()
                .contentShape(.rect)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            #if !os(macOS)
                .background {
                    if readsReservedRegions {
                        ReservedRegionsReader(regions: $reservedRegions)
                    }
                }
            #endif
                .ignoresSafeArea()
                .animation(.bouncy(duration: 0.3, extraBounce: 0), value: isExpanded)
        }
    }

    /// Toast View Content
    @ViewBuilder
    func ToastContent(_ layout: ToastLayout) -> some View {
        if let toast {
            let isIslandAbove = layout.island == .topCenter
            /// Under a Dynamic Island at the top center, a toast with a link moves only its text down below
            /// the island, keeping the icon level with the title. Any other toast moves its icon and text
            /// down together, the icon centered on the text.
            let movesOnlyTextBelowIsland = isIslandAbove && toast.hasActionLink
            let movesContentBelowIsland = isIslandAbove && !toast.hasActionLink
            HStack(spacing: 10) {
                Image(systemSymbol: toast.symbol)
                    .font(toast.symbolFont)
                    .foregroundStyle(toast.symbolForegroundStyle.0, toast.symbolForegroundStyle.1)
                    /// Optional: .symbolEffect(.wiggle, value: isExpanded)
                    .frame(width: 50)

                VStack(alignment: .leading, spacing: 4) {
                    if movesOnlyTextBelowIsland {
                        Spacer(minLength: 0)
                    }

                    Text(toast.title)
                        .font(.callout)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)

                    if !toast.message.isEmpty {
                        Text(toast.message)
                            .font(.caption)
                            .foregroundStyle(.white.secondary)
                            .lineLimit(toast.hasActionLink ? 2 : 1)
                    }

                    if toast.hasActionLink, let actionTitle = toast.actionTitle {
                        Text(actionTitle)
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundStyle(FrontendColors.amberColor.color)
                            .accessibilityAddTraits(.isLink)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.bottom, movesOnlyTextBelowIsland ? 12 : 0)
                .lineLimit(1)
            }
            .frame(maxHeight: .infinity, alignment: movesContentBelowIsland ? .bottom : .center)
            .padding(.bottom, movesContentBelowIsland ? 12 : 0)
            .padding(layout.contentInsets(layoutDirection: layoutDirection))
            // One element, so VoiceOver reads the toast as a whole, a toast with an action as a button, and
            // offers a way to put a persistent toast away.
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(toast.action != nil ? .isButton : [])
            .accessibilityActions {
                if let onDismiss {
                    Button(L10n.closeLabel, action: onDismiss)
                }
            }
            .accessibilityAction(.escape) {
                onDismiss?()
            }
            .accessibilityIdentifier(toast.id)
            .compositingGroup()
            .blur(radius: isExpanded ? 0 : 5)
            .opacity(isExpanded ? 1 : 0)
        }
    }

    private struct Rim: ViewModifier {
        private static let color = Color.white.opacity(0.22)
        private static let width: CGFloat = 1
        private static let appearAnimation = Animation.easeOut(duration: 0.2).delay(0.12)
        private static let disappearAnimation = Animation.easeOut(duration: 0.08)

        let isVisible: Bool

        func body(content: Content) -> some View {
            content
                .overlay {
                    LinearGradient(colors: [Self.color, .clear], startPoint: .bottom, endPoint: .top)
                        .mask { content }
                        .animation(isVisible ? Self.appearAnimation : Self.disappearAnimation) { gradient in
                            gradient
                                .opacity(isVisible ? 1 : 0)
                        }
                }
                .overlay {
                    content
                        .padding(Self.width)
                }
        }
    }
}
