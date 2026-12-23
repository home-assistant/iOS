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

    weak var interfaceController: CPInterfaceController?
    /// Set only by tests, which cannot construct a `CPInterfaceController`.
    var alertPresenterOverride: CarPlayAlertPresenting?
    var alertPresenter: CarPlayAlertPresenting? {
        alertPresenterOverride ?? interfaceController
    }

    var template: CPListTemplate

    /// The cards that open CarPlay's video player came with iOS 26.4.
    private static var isAvailable: Bool {
        guard #available(iOS 26.4, *) else { return false }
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
        rows = []
        paginatedList.updateItems(items: [any CPListTemplateItem]())
    }

    func show(cameras: [CarPlayCamera]) {
        guard #available(iOS 26.4, *) else { return }
        template.emptyViewSubtitleVariants = [L10n.CameraList.Empty.message]

        let rowSize = CarPlayCondensedEntitiesGroup.size
        rows = stride(from: 0, to: cameras.count, by: rowSize).map { startIndex in
            let rowCameras = Array(cameras[startIndex ..< min(startIndex + rowSize, cameras.count)])
            let item = CPListImageRowItem(
                text: nil,
                cardElements: rowCameras.map(makeElement),
                allowsMultipleLines: true
            )
            item.listImageRowHandler = { [weak self] _, index, completion in
                guard let self, rowCameras.indices.contains(index) else { return completion() }
                select(rowCameras[index], completion: completion)
            }
            return (item, rowCameras)
        }
        paginatedList.updateItems(items: rows.map(\.item))
    }

    /// Redraws only the rows showing one of these cameras. Reloading the list instead redraws the whole
    /// screen and drops a tap in progress.
    func updateRows(containing entityIds: Set<String>) {
        guard #available(iOS 26.4, *) else { return }
        for row in rows where row.cameras.contains(where: { entityIds.contains($0.entityId) }) {
            row.item.elements = row.cameras.map(makeElement)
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

    @available(iOS 26.4, *)
    private func makeElement(for camera: CarPlayCamera) -> CPListImageRowItemCardElement {
        // CarPlay leaves out the subtitle of cards that play something, so the area is on the image.
        let area = camera.areaName.map {
            CPImageOverlay(
                text: $0,
                textColor: .white,
                backgroundColor: .black.withAlphaComponent(0.6),
                alignment: .leading
            )
        }
        let element = CPListImageRowItemCardElement(
            thumbnail: CPThumbnailImage(
                image: CarPlayCameraCardImage.image(from: viewModel.snapshot(for: camera)),
                imageOverlay: area,
                sportsOverlay: nil
            ),
            title: camera.name,
            subtitle: camera.isAvailable ? nil : Domain.camera.localizedState(for: Domain.State.unavailable.rawValue),
            tintColor: nil
        )
        element.isEnabled = camera.isAvailable
        // This makes CarPlay open its video player when the card is selected. Where video isn't supported
        // it would open Now Playing instead, on top of the alert explaining that. A live stream has no
        // elapsed time or duration.
        element.playbackConfiguration = isVideoSupported() ? CPPlaybackConfiguration(
            preferredPresentation: .video,
            playbackAction: .play,
            elapsedTime: .zero,
            duration: .zero
        ) : nil
        return element
    }
}
