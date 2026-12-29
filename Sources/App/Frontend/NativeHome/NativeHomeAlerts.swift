import Shared
import SwiftUI

/// The two things the app's own pages say in an alert: the question an action asks before it
/// runs, and that something asked for has no native version yet.
///
/// An alert is said from whatever is on top. The pages carry this, and so does each sheet over
/// them, and only the one on top answers.
struct NativeHomeAlerts: ViewModifier {
    @ObservedObject var router: NativeHomeRouter
    let context: DashboardContext
    /// Whether this is the copy on top, which is the one that speaks.
    let isActive: Bool

    func body(content: Content) -> some View {
        content
            // What an action asks before it runs, when its configuration says to ask.
            .alert(
                router.confirmation?.confirmation.title ?? "",
                isPresented: Binding(
                    get: { isActive && router.confirmation != nil },
                    set: { isPresented in
                        if !isPresented {
                            router.confirmation = nil
                        }
                    }
                ),
                presenting: router.confirmation
            ) { request in
                Button(request.confirmation.dismissText ?? L10n.cancelLabel, role: .cancel) {}
                Button(request.confirmation.confirmText ?? L10n.okLabel) {
                    context.confirm(request)
                }
            } message: { request in
                Text(context.confirmationText(for: request))
            }
            // What was asked for and has no native version yet is said, not swapped for
            // something else.
            .alert(
                router.unsupportedAction?.title ?? L10n.NativeHome.Unsupported.title,
                isPresented: Binding(
                    get: { isActive && router.unsupportedAction != nil },
                    set: { isPresented in
                        if !isPresented {
                            router.unsupportedAction = nil
                        }
                    }
                ),
                presenting: router.unsupportedAction
            ) { _ in
                Button(L10n.okLabel, role: .cancel) {}
            } message: { action in
                Text(action.message)
            }
    }
}

#Preview {
    let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
    Color.clear
        .modifier(NativeHomeAlerts(router: viewModel.router, context: viewModel.context, isActive: true))
}
