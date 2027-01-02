#if !os(macOS)
import CarPlay
import Foundation
import HAKit
import Shared

/// The Cameras tab: one card per camera of the server selected in the CarPlay settings, with a still
/// of it. Selecting a card plays the camera live in CarPlay's own video player.
final class CarPlayCamerasTemplate: CarPlayTemplateProvider {
    private let viewModel: CarPlayCamerasViewModel
    private let isVideoSupported: () -> Bool
    private let paginatedList = CarPlayPaginatedListTemplate(
        title: L10n.CarPlay.Navigation.Tab.cameras,
        templateItems: []
    )
    private var rows: [(item: CPListImageRowItem, cameras: [CarPlayCamera])] = []
    /// Time between two rows getting the stills kept on the phone. CarPlay shows nothing of the list until
    /// it has received all of it, so only the first row starts with them.
    private static let rowInterval: TimeInterval = 0.5
    /// The rows still without them, and the work that gives them to the next one.
    private var rowsWithoutStills: Set<Int> = []
    private var pendingRowStills: DispatchWorkItem?

    weak var interfaceController: CPInterfaceController?
    /// Set only by tests, which cannot construct a `CPInterfaceController`.
    var alertPresenterOverride: CarPlayAlertPresenting?
    var alertPresenter: CarPlayAlertPresenting? {
        alertPresenterOverride ?? interfaceController
    }

    var template: CPListTemplate

    /// The cards that open CarPlay's video player came with iOS 26.4.
    private static var isAvailable: Bool {
        guard #available(iOS 26.4, macOS 26.4, *) else { return false }
        return true
    }

    init(
        viewModel: CarPlayCamerasViewModel,
        isVideoSupported: @escaping () -> Bool = { [videoSupport = CarPlayVideoSupport()] in videoSupport.isSupported }
    ) {
        self.viewModel = viewModel
        self.isVideoSupported = isVideoSupported
        guard let listTemplate = paginatedList.listTemplate else { fatalError("Expected a CPListTemplate") }
        self.template = listTemplate
        template.tabTitle = L10n.CarPlay.Navigation.Tab.cameras
        template.tabImage = Domain.camera.icon().carPlayIcon()
        viewModel.templateProvider = self
        showLoading()
    }

    func templateWillDisappear(template: CPTemplate) {
        /* no-op */
    }

    func templateWillAppear(template: CPTemplate) {
        guard template == self.template else { return }
        viewModel.listWillAppear()
    }

    func entitiesStateChange(serverId: String, entities: HACachedStates) {
        viewModel.update(serverId: serverId, entities: entities)
    }

    func update() {
        /* no-op */
    }

    func selectServer(id: String) {
        viewModel.selectServer(id: id)
    }

    func stopPlayback() {
        viewModel.stopPlayback()
    }

    func showLoading() {
        template.emptyViewSubtitleVariants = [
            Self.isAvailable ? L10n.CarPlay.State.Loading.title : L10n.CarPlay.Cameras.Requirement.subtitle,
        ]
        pendingRowStills?.cancel()
        rowsWithoutStills = []
        rows = []
        paginatedList.updateItems(items: [any CPListTemplateItem]())
    }

    func show(cameras: [CarPlayCamera]) {
        guard #available(iOS 26.4, macOS 26.4, *) else { return }
        template.emptyViewSubtitleVariants = [L10n.CameraList.Empty.message]

        let rowSize = CarPlayCondensedEntitiesGroup.size
        rows = stride(from: 0, to: cameras.count, by: rowSize).map { startIndex in
            let rowCameras = Array(cameras[startIndex ..< min(startIndex + rowSize, cameras.count)])
            let item = CPListImageRowItem(
                text: nil,
                cardElements: rowCameras.map { makeElement(for: $0, showsStill: startIndex == 0) },
                allowsMultipleLines: true
            )
            item.listImageRowHandler = { [weak self] _, index, completion in
                guard let self, rowCameras.indices.contains(index) else { return completion() }
                select(rowCameras[index], completion: completion)
            }
            return (item, rowCameras)
        }
        rowsWithoutStills = Set(rows.indices.dropFirst().filter { index in
            rows[index].cameras.contains { viewModel.snapshot(for: $0) != nil }
        })
        paginatedList.updateItems(items: rows.map(\.item))
        scheduleRowStills()
    }

    @available(iOS 26.4, macOS 26.4, *)
    private func scheduleRowStills() {
        pendingRowStills?.cancel()
        guard !rowsWithoutStills.isEmpty else { return }
        let work = DispatchWorkItem { [weak self] in
            guard let self, let index = rowsWithoutStills.min() else { return }
            drawRow(at: index)
            scheduleRowStills()
        }
        pendingRowStills = work
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.rowInterval, execute: work)
    }

    @available(iOS 26.4, macOS 26.4, *)
    private func drawRow(at index: Int) {
        rowsWithoutStills.remove(index)
        rows[index].item.elements = rows[index].cameras.map { makeElement(for: $0) }
    }

    /// Redraws only the rows showing one of these cameras. Reloading the list instead redraws the whole
    /// screen and drops a tap in progress.
    func updateRows(containing entityIds: Set<String>) {
        guard #available(iOS 26.4, macOS 26.4, *) else { return }
        for index in rows.indices where rows[index].cameras.contains(where: { entityIds.contains($0.entityId) }) {
            drawRow(at: index)
        }
    }

    private func select(_ camera: CarPlayCamera, completion: @escaping () -> Void) {
        guard isVideoSupported() else {
            presentOperationFailure(.videoNotSupported)
            completion()
            return
        }
        viewModel.play(camera, completion: completion)
    }

    @available(iOS 26.4, macOS 26.4, *)
    private func makeElement(
        for camera: CarPlayCamera,
        showsStill: Bool = true
    ) -> CPListImageRowItemCardElement {
        CarPlayCameraCard.element(
            for: camera,
            still: showsStill ? viewModel.snapshot(for: camera) : nil,
            isVideoSupported: isVideoSupported()
        )
    }
}
#endif
