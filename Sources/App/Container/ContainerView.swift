import PromiseKit
import Shared
import SwiftUI

struct ContainerView: View {
    @StateObject private var state = OnboardingStateObservable()
    @StateObject private var viewModel = ContainerViewModel()
    /// This scene's Settings presenter, owned by `ConditionalContainerView`.
    @ObservedObject var appSettings: AppSettingsPresenter
    /// Reports this window's camera overlay source so `KioskView` can scope screensaver suppression to
    /// its own window on multi-window platforms.
    var onCameraOverlaySourceChange: ((ObjectIdentifier) -> Void)?
    @State private var coordinator = AppContainerCoordinator()

    var body: some View {
        Group {
            switch state.screen {
            case let .onboarding(style):
                OnboardingNavigationView(onboardingStyle: style)
                    .id(style)
            case let .webView(server, initialPath):
                frontend(server: server, initialPath: initialPath)
            case .recoveredServerImport:
                RecoveredServersImportView(onImport: { state.completeRecoveredServerImport() })
            case let .recoveredServerReauth(server):
                RecoveredServerReauthView(server: server, state: state)
            case .migrationHandoff:
                AppMigrationExportContainerView()
            }
        }
        .navigationTitle(" ") // Remove default macOS title
        .onAppear {
            bindCoordinator()
            fadeOutLaunchSplashIfNeeded(for: state.screen)
        }
        .onChange(of: state.screen) { screen in
            fadeOutLaunchSplashIfNeeded(for: screen)
        }
        .onContinueUserActivity(SceneActivity.webView.activityIdentifier, perform: coordinator.openPage)
        // `fullScreenCover` is deliberately left alone: it carries the forced onboarding-permissions
        // decision, which a deep link must not be able to skip.
        .dismissesOnAppNavigation { viewModel.presentedSheet = nil }
        .sheet(item: $viewModel.presentedSheet) { sheet in
            switch sheet {
            case .assistSettings:
                AssistSettingsView()
            case let .downloadManager(viewModel):
                // The case is only ever set on iOS 17+ (the `WKDownload` delegate path); guard for the floor.
                #if os(macOS)
                if #available(macOS 14.0, *) {
                    DownloadManagerView(viewModel: viewModel)
                }
                #else
                if #available(iOS 17.0, *) {
                    DownloadManagerView(viewModel: viewModel)
                    #if !targetEnvironment(macCatalyst)
                        .presentationDetents([.medium, .large])
                    #endif
                }
                #endif
            }
        }
        .fullScreenCover(item: $viewModel.fullScreenCover, onDismiss: { refreshWebView() }) { cover in
            switch cover {
            case let .onboardingPermissions(server, steps):
                NavigationView {
                    OnboardingPermissionsNavigationView(
                        onboardingServer: server,
                        steps: steps,
                        onDismiss: { viewModel.fullScreenCover = nil }
                    )
                    .toolbar {
                        // Trailing, so it stays clear of the back button on the home network step
                        ToolbarItem(placement: .topBarTrailing) {
                            CloseButton { viewModel.fullScreenCover = nil }
                        }
                    }
                }
                .navigationViewStyle(.stack)
                .injectingViewControllerProvider()
            }
        }
    }

    /// The frontend stands alone, with Settings presented over it as a sheet. A navigation container around
    /// it would make iOS 27.1 reserve iPhone Duo's vertical bar: an 84 pt safe-area strip the frontend never
    /// fills, on the outer edge of its Split View pane.
    private func frontend(server: Server, initialPath: String?) -> some View {
        homeAssistant(server: server, initialPath: initialPath)
            .id(server.identifier.rawValue)
        #if os(macOS)
            .onDisappear {
                if let webViewController = coordinator.frontend as? WebViewController {
                    Current.sceneManager.unregisterWebViewController(webViewController)
                }
                Current.sceneManager.unregisterAppCoordinator(coordinator)
            }
        #endif
    }

    private func homeAssistant(server: Server, initialPath: String?) -> HomeAssistantView {
        let onWebViewController: (WebViewController) -> Void = { webViewController in
            bindCoordinator()
            coordinator.setFrontend(webViewController)
            Current.sceneManager.setWebViewController(webViewController)
        }
        #if os(macOS)
        return HomeAssistantView(
            server: server,
            initialPath: initialPath,
            appCoordinator: coordinator,
            onWebViewController: onWebViewController
        )
        #else
        return HomeAssistantView(
            server: server,
            initialPath: initialPath,
            appCoordinator: coordinator,
            onWebViewController: onWebViewController,
            onNativeFrontend: { nativeFrontend in
                // The App Labs native home: the app's own pages are the frontend, with no web view.
                bindCoordinator()
                coordinator.setFrontend(nativeFrontend)
                Current.sceneManager.nativeFrontendDidStart(nativeFrontend)
            }
        )
        #endif
    }

    private func bindCoordinator() {
        coordinator.bind(state: state, viewModel: viewModel, appSettings: appSettings)
        onCameraOverlaySourceChange?(ObjectIdentifier(coordinator.windowCameraOverlayPresenter))
        Current.sceneManager.registerAppCoordinator(coordinator)
    }

    /// The recovered-server screens have no Home Assistant logo for the launch splash to morph into, so
    /// fade the splash out as soon as one of them becomes the top-level screen.
    private func fadeOutLaunchSplashIfNeeded(for screen: OnboardingStateObservable.Screen) {
        switch screen {
        case .recoveredServerImport, .recoveredServerReauth, .migrationHandoff:
            LaunchSplashOverlayState.shared.fadeOut()
        case .onboarding, .webView:
            break
        }
    }

    /// Re-evaluates the web view after a forced cover (onboarding permissions) is dismissed, mirroring the
    /// old `presentOverlayController`'s `onDisappear { refresh() }`.
    private func refreshWebView() {
        Current.sceneManager.withFrontend { $0.refresh() }
    }
}
