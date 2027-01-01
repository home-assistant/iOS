import HADashboardPanelsKit
import Shared
import SwiftUI

/// What a tap on a native dashboard presents over it: an entity's details, the server's
/// notifications, Assist, the question an action asks before it runs, and the alert for what has
/// no native version yet.
///
/// A sheet presents from the screen on top. The pages, a page shown over them and the sheet over
/// either all carry this modifier, and each only answers while it is the one on top. An editor over
/// the whole screen is presented by whichever is, and answers in its place while it is up.
struct NativeHomePresentations: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel
    let transitionNamespace: Namespace.ID
    /// Whether this copy is the one on the screen on top, which is the one that answers.
    let isOnTop: Bool
    /// Whether this copy is the one inside an automation's, a script's or a scene's editor.
    var isInEditor = false

    private var answers: Bool {
        isOnTop && (isInEditor || viewModel.router.editor == nil)
    }

    func body(content: Content) -> some View {
        content
            // An entity's details, out of the card or badge that was tapped.
            .sheet(item: Binding(
                get: { answers ? viewModel.router.moreInfo : nil },
                set: { viewModel.router.moreInfo = $0 }
            )) { target in
                DashboardMoreInfoView(
                    entity: viewModel.context.states.observable(for: target.entityId),
                    onClose: { viewModel.router.moreInfo = nil }
                )
                .nativeHomeThemeRebuild(viewModel)
                // What the details ask for and cannot have is said over the details.
                .modifier(NativeHomeAlerts(router: viewModel.router, context: viewModel.context, isActive: true))
                .nativeHomeEnvironment(viewModel)
                .presentationDetents(DashboardMoreInfoView.detents(forEntityId: target.entityId))
                .modify { view in
                    if #available(iOS 18.0, *), let sourceID = target.sourceID {
                        view.navigationTransition(.zoom(
                            sourceID: sourceID,
                            in: viewModel.router.cardNamespace(in: transitionNamespace)
                        ))
                    } else {
                        view
                    }
                }
            }
            // A camera, in the app's own player over the whole screen, out of the card that was
            // tapped.
            .fullScreenCover(item: Binding(
                get: { answers ? viewModel.router.camera : nil },
                set: { viewModel.router.camera = $0 }
            )) { target in
                CameraPlayerView(
                    server: viewModel.server,
                    cameraEntityId: target.entityId,
                    cameraName: viewModel.context.entityName(target.entityId)
                )
                // A kiosk holds its screensaver back while a camera is on screen.
                .onAppear { Current.kiosk.setCameraOverlayVisible(true) }
                .onDisappear { Current.kiosk.setCameraOverlayVisible(false) }
                .modify { view in
                    if #available(iOS 18.0, *), let sourceID = target.sourceID {
                        view.navigationTransition(.zoom(
                            sourceID: sourceID,
                            in: viewModel.router.cardNamespace(in: transitionNamespace)
                        ))
                    } else {
                        view
                    }
                }
            }
            // Assist, which is a screen of the app's own.
            .fullScreenCover(item: Binding(
                get: { answers ? viewModel.router.assist : nil },
                set: { viewModel.router.assist = $0 }
            )) { request in
                AssistView.build(
                    server: request.server(shown: viewModel.server),
                    preferredPipelineId: request.pipelineId,
                    autoStartRecording: request.startsListening
                ) {
                    viewModel.router.assist = nil
                }
            }
            // The search, which the tab bar's search button and the menu open.
            .sheet(isPresented: Binding(
                get: { answers && viewModel.router.isShowingSearch },
                set: { viewModel.router.isShowingSearch = $0 }
            )) {
                NativeHomeSearchView(viewModel: viewModel)
                    .nativeHomeThemeRebuild(viewModel)
                    .nativeHomeEnvironment(viewModel)
            }
            // The user's profile, which the picture in the bar opens.
            .sheet(isPresented: Binding(
                get: { answers && viewModel.router.isShowingProfile },
                set: { viewModel.router.isShowingProfile = $0 }
            )) {
                NativeHomeProfileSheet(viewModel: viewModel)
                    .nativeHomeThemeRebuild(viewModel)
                    // What the profile asks for and cannot have is said over it.
                    .modifier(NativeHomeAlerts(router: viewModel.router, context: viewModel.context, isActive: true))
                    .nativeHomeEnvironment(viewModel)
            }
            // The home dashboard's editor, which its menu opens. Its link to the areas' page
            // closes it and goes there.
            .sheet(isPresented: Binding(
                get: { answers && viewModel.router.isEditingHome },
                set: { viewModel.router.isEditingHome = $0 }
            )) {
                DashboardEditHomeSheet(host: viewModel, onOpenAreas: {
                    viewModel.router.openPage("/config/areas")
                }, onSaved: {
                    viewModel.sayItIsSaved()
                })
                .nativeHomeEnvironment(viewModel)
            }
            // The security summary's editor, which its page's menu opens.
            .sheet(isPresented: Binding(
                get: { answers && viewModel.router.isEditingSecurity },
                set: { viewModel.router.isEditingSecurity = $0 }
            )) {
                DashboardEditSecuritySheet(host: viewModel)
                    .nativeHomeEnvironment(viewModel)
            }
            // An area's editor, which its page and its card's sheet open. An area deleted from it
            // takes its page along.
            .sheet(item: Binding(
                get: { answers ? viewModel.router.editedArea : nil },
                set: { viewModel.router.editedArea = $0 }
            )) { area in
                RegistriesAreaEditorSheet(host: viewModel, areaId: area.id, onDeleted: {
                    viewModel.router.leaveArea(area.id)
                })
                .nativeHomeEnvironment(viewModel)
            }
            // What the bar's "+" adds to Home Assistant.
            .sheet(item: Binding(
                get: { answers ? viewModel.router.addition : nil },
                set: { viewModel.router.addition = $0 }
            )) { addition in
                NativeHomeAdditionSheet(viewModel: viewModel, addition: addition)
                    .nativeHomeEnvironment(viewModel)
            }
            // The editor of one of the user's dashboards, which its page's menu opens, over the
            // whole screen.
            .fullScreenCover(item: Binding(
                get: { answers ? viewModel.router.editedDashboard : nil },
                set: { viewModel.router.editedDashboard = $0 }
            )) { edited in
                DashboardEditorScreen(
                    host: viewModel,
                    urlPath: DashboardEditorAddress.urlPath(of: edited.urlPath),
                    viewIndex: edited.viewIndex,
                    strings: NativeHomeWords.current.dashboardEditor,
                    generator: viewModel.generator,
                    onDone: { index in
                        Task {
                            await viewModel.finishEditing(edited, onViewAt: index)
                        }
                    }
                )
                .nativeHomeEnvironment(viewModel)
            }
            // The editor of an automation, a script or a scene, over the whole screen.
            .fullScreenCover(item: Binding(
                get: { isOnTop && !isInEditor ? viewModel.router.editor : nil },
                set: { viewModel.router.editor = $0 }
            )) { editor in
                NativeHomeEditorView(viewModel: viewModel, editor: editor)
            }
            // The server's notifications, where the frontend has a panel beside its sidebar.
            .sheet(isPresented: Binding(
                get: { answers && viewModel.router.isShowingNotifications },
                set: { viewModel.router.isShowingNotifications = $0 }
            )) {
                NativeHomeNotificationsView(viewModel: viewModel)
                    .nativeHomeThemeRebuild(viewModel)
                    .modify { view in
                        // Out of the bell in the bar, and back into it, where a bar's item can
                        // be what a screen grows out of.
                        if #available(iOS 26.0, *), let sourceID = viewModel.router.notificationsSourceID {
                            view.navigationTransition(.zoom(sourceID: sourceID, in: transitionNamespace))
                        } else {
                            view
                        }
                    }
            }
            // The alerts, unless an entity's details, a camera or the profile are up: an alert is
            // said from whatever is on top, and the details and the profile carry their own.
            .modifier(NativeHomeAlerts(
                router: viewModel.router,
                context: viewModel.context,
                isActive: answers
                    && viewModel.router.moreInfo == nil
                    && viewModel.router.camera == nil
                    && !viewModel.router.isShowingProfile
            ))
    }
}

#Preview {
    Color.clear
        .modifier(NativeHomePresentations(
            viewModel: NativeHomeViewModel(server: ServerFixture.standard),
            transitionNamespace: Namespace().wrappedValue,
            isOnTop: true
        ))
}
