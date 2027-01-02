import HAKit
import Shared
import SwiftUI

/// An entity's screen as the watch presents it: the screen itself under the entity's name, its
/// buttons in the system's bars, the Digital Crown on its value, and the pages it can open.
struct WatchEntityScreenHost: View {
    @StateObject private var viewModel: WatchEntityScreenViewModel
    @State private var path: [WatchEntityScreenRoute] = []
    @State private var menus: [WatchEntityMenu] = []
    @State private var codeCommand: WatchEntityCommand?
    @State private var textCommand: WatchEntityCommand?
    @State private var textKey = ""
    @State private var textIsSecret = false
    @State private var text = ""
    @State private var dateEdit: WatchEntityDateEdit?

    private let name: String?

    /// - Parameter name: what the place the screen was opened from calls the entity, such as the name
    ///   given to a watch item. Without one the entity's own name is shown once its state is read.
    init(entityId: String, serverId: String, name: String?) {
        self.name = name
        self._viewModel = .init(wrappedValue: .init(entityId: entityId, serverId: serverId))
    }

    private var title: String {
        if let name, !name.isEmpty {
            return name
        }
        return viewModel.name ?? ""
    }

    var body: some View {
        NavigationStack(path: $path) {
            root
                // The one thing every screen says about the entity besides its state: which one it is.
                .navigationTitle(Text(verbatim: title))
                // White like the clock above it: the system's colour is lost on a bright screen.
                .toolbarForegroundStyle(.white, for: .navigationBar)
                .navigationDestination(for: WatchEntityScreenRoute.self) { route in
                    page(route)
                }
        }
        // The app's tint would fill the close button and the corner buttons with its blue.
        .tint(nil)
        .onAppear { viewModel.start() }
        .onDisappear { viewModel.stop() }
    }

    @ViewBuilder
    private var root: some View {
        if let screen = viewModel.screen {
            screenView(screen)
                .modifier(WatchEntityBars(screen: screen, onAction: handle))
                .modifier(WatchEntityCrown(
                    level: screen.isUnavailable ? nil : screen.level,
                    value: Binding(get: { viewModel.levelValue }, set: { viewModel.levelValue = $0 })
                ))
        } else {
            ProgressView().progressViewStyle(.circular)
        }
    }

    private func screenView(_ screen: WatchEntityScreen) -> some View {
        let view = WatchEntityScreenView(
            screen: screen,
            chrome: WatchEntityBars.isAvailable ? .system : .drawn,
            image: viewModel.image,
            // A camera's stream, over its picture.
            live: AnyView(WatchCameraLiveView(entityId: viewModel.entityId, serverId: viewModel.serverId)),
            onAction: handle,
            onColors: { path.append(.colors) }
        )
        return GeometryReader { proxy in
            view.gesture(DragGesture(minimumDistance: 8).onChanged { gesture in
                // A drag moves the colour to where the finger is, as the crown does step by step.
                guard let origin = view.dragOrigin, let level = screen.level else { return }
                let size = CGSize(
                    width: proxy.size.width + proxy.safeAreaInsets.leading + proxy.safeAreaInsets.trailing,
                    height: proxy.size.height + proxy.safeAreaInsets.top + proxy.safeAreaInsets.bottom
                )
                let fill = WatchEntityFillShape.level(at: gesture.location, in: size, origin: origin)
                viewModel.setLevel(level.value(atFill: fill))
            }, including: view.dragOrigin == nil ? .subviews : .all)
        }
        .ignoresSafeArea()
        .allowsHitTesting(!screen.isUnavailable)
    }

    private func handle(_ action: WatchEntityAction) {
        switch action {
        case let .call(command):
            viewModel.send(command)
            // A choice made in a list returns to the screen it changes.
            path.removeAll()
        case .confirm:
            // The button that holds the question asks it, and reports the call once the answer is yes.
            break
        case let .menu(menu):
            menus.append(menu)
            path.append(.menu(menus.count - 1))
        case let .code(command):
            codeCommand = command
            path.append(.code)
        case let .text(current, key, isSecret, command):
            text = current
            textKey = key
            textIsSecret = isSecret
            textCommand = command
            path.append(.text)
        case let .editDate(edit):
            dateEdit = edit
            path.append(.date)
        case .rooms:
            path.append(.rooms)
        case .alternate:
            viewModel.toggleAlternate()
        case .refresh:
            viewModel.refreshPicture()
        }
    }

    @ViewBuilder
    private func page(_ route: WatchEntityScreenRoute) -> some View {
        switch route {
        case let .menu(index):
            if menus.indices.contains(index) {
                WatchEntityMenuView(menu: menus[index], onAction: handle)
                    .navigationTitle(Text(verbatim: menus[index].title))
            }
        case .colors:
            if let colors = viewModel.screen?.colors {
                WatchEntityColorPresetsView(
                    colors: colors,
                    onPreset: { viewModel.send($0.command) },
                    onWheel: { path.append(.colorWheel) },
                    onTemperature: { path.append(.colorTemperature) }
                )
            }
        case .colorWheel:
            WatchEntityColorWheelPage(
                colors: viewModel.screen?.colors,
                onConfirm: { command in
                    viewModel.send(command)
                    path.removeLast()
                },
                onCancel: { path.removeLast() }
            )
        case .colorTemperature:
            if let colors = viewModel.screen?.colors, let range = colors.temperatureRange {
                WatchEntityColorTemperaturePage(
                    colors: colors,
                    range: range,
                    onConfirm: { command in
                        viewModel.send(command)
                        path.removeLast()
                    },
                    onCancel: { path.removeLast() }
                )
            }
        case .code:
            WatchEntityKeypadPage { code in
                if let codeCommand {
                    viewModel.send(codeCommand.adding("code", code))
                }
                path.removeAll()
            }
        case .text:
            WatchEntityTextPage(text: text, isSecret: textIsSecret) { edited in
                if let textCommand {
                    viewModel.send(textCommand.adding(textKey, edited))
                }
                path.removeAll()
            }
        case .date:
            if #available(watchOS 10.0, *), let dateEdit {
                WatchEntityDatePage(edit: dateEdit) { command in
                    viewModel.send(command)
                    path.removeAll()
                }
            }
        case .rooms:
            WatchEntityRoomsPage(entityId: viewModel.entityId, serverId: viewModel.serverId)
        }
    }
}

#Preview {
    WatchEntityScreenHost(entityId: "light.living_room", serverId: "1", name: "Living room")
}
