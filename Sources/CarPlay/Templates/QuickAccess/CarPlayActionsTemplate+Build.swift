#if canImport(CarPlay)
import Foundation
import Shared

extension CarPlayQuickAccessTemplate {
    /// - Parameter isOpened: whether the tab is on screen from the start.
    static func build(isOpened: Bool) -> any CarPlayTemplateProvider {
        CarPlayQuickAccessTemplate(viewModel: .init(), isOpened: isOpened)
    }

    /// Builds a tab rendering the given Quick Access folder's items.
    static func buildFolderTab(folder: MagicItem, isOpened: Bool) -> any CarPlayTemplateProvider {
        CarPlayQuickAccessTemplate(
            viewModel: .init(source: .folder(folderId: folder.id)),
            folder: folder,
            isOpened: isOpened
        )
    }
}
#endif
