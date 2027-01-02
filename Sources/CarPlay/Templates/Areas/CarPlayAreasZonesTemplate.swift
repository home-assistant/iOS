#if canImport(CarPlay)
import CarPlay
import Foundation
import HAKit
import Shared

final class CarPlayAreasZonesTemplate: CarPlayTemplateProvider {
    private var childTemplateProvider: (any CarPlayTemplateProvider)?
    private let viewModel: CarPlayAreasViewModel
    private let paginatedList = CarPlayPaginatedListTemplate(
        title: L10n.CarPlay.Navigation.Tab.areas,
        templateItems: []
    )

    var template: CPListTemplate
    weak var interfaceController: CPInterfaceController?

    init(viewModel: CarPlayAreasViewModel) {
        self.viewModel = viewModel
        guard let template = paginatedList.listTemplate else {
            fatalError("Expected CarPlayPaginatedListTemplate to create a CPListTemplate")
        }
        self.template = template
        template.tabImage = MaterialDesignIcons.sofaIcon.carPlayIcon()
        template.tabTitle = L10n.CarPlay.Navigation.Tab.areas

        viewModel.templateProvider = self
    }

    func templateWillDisappear(template: CPTemplate) {
        if template == self.template {
            viewModel.cancelRequest()
        }
        childTemplateProvider?.templateWillDisappear(template: template)
    }

    func templateWillAppear(template: CPTemplate) {
        if template == self.template {
            update()
        }
        childTemplateProvider?.templateWillAppear(template: template)
    }

    func entitiesStateChange(serverId: String, entities: HACachedStates) {
        viewModel.entitiesStateChange(serverId: serverId, entities: entities)
    }

    func update() {
        viewModel.update()
    }

    func updateAreaItems(items: [any CPListTemplateItem]) {
        paginatedList.updateItems(items: items)
    }

    func presentEntitiesList(template: CarPlayEntitiesListTemplate) {
        template.interfaceController = interfaceController

        let accepted = interfaceController?.pushTemplateWithinDepthLimit(
            template.template,
            animated: true,
            completion: nil
        )
        if accepted != false {
            childTemplateProvider = template
        }
    }
}
#endif
