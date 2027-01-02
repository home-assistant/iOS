#if canImport(CarPlay)
import CarPlay
import Foundation
import SFSafeSymbols
import Shared

final class CarPlayPaginatedListTemplate {
    enum PaginationStyle {
        case inline
        case navigation
    }

    enum PageDirection {
        case next
        case previous
    }

    private struct PageButtons: Equatable {
        static let none = PageButtons(hasPrevious: false, hasNext: false)

        let hasPrevious: Bool
        let hasNext: Bool
    }

    private enum Content {
        case list([any CPListTemplateItem], supportsInlinePagination: Bool)
        case grid([CPGridButton])
    }

    private var content: Content
    private var footerItems: [any CPListTemplateItem] = []
    private var currentPage: Int
    private let title: String
    private let paginationStyle: PaginationStyle
    /// Shortest time between two updates sent to CarPlay, or 0 to send each one right away. Updates
    /// arriving sooner are merged, as HomeView stops responding when a list is reloaded in bursts.
    private let minimumUpdateInterval: TimeInterval
    private var isWaitingForNextUpdate = false
    private var hasPendingUpdate = false
    /// Changes whenever a placeholder takes over, so updates queued before it are dropped.
    private var updateGeneration = 0
    private var pageButtons = PageButtons.none

    private(set) var template: CPTemplate
    var listTemplate: CPListTemplate? { template as? CPListTemplate }
    var gridTemplate: CPGridTemplate? { template as? CPGridTemplate }

    init(
        title: String,
        items: [CPListItem],
        paginationStyle: PaginationStyle = .navigation,
        minimumUpdateInterval: TimeInterval = 0
    ) {
        self.title = title
        self.minimumUpdateInterval = minimumUpdateInterval
        self.content = .list(items, supportsInlinePagination: true)
        self.paginationStyle = paginationStyle
        self.currentPage = 0
        self.template = CPListTemplate(title: title, sections: [])
    }

    init(
        title: String,
        templateItems: [any CPListTemplateItem],
        paginationStyle: PaginationStyle = .navigation
    ) {
        self.title = title
        self.minimumUpdateInterval = 0
        self.content = .list(templateItems, supportsInlinePagination: false)
        self.paginationStyle = paginationStyle
        self.currentPage = 0
        self.template = CPListTemplate(title: title, sections: [])
    }

    init(title: String, gridButtons: [CPGridButton], paginationStyle: PaginationStyle = .navigation) {
        self.title = title
        self.minimumUpdateInterval = 0
        self.content = .grid(gridButtons)
        self.paginationStyle = paginationStyle == .inline ? .navigation : paginationStyle
        self.currentPage = 0
        if #available(iOS 26.0, macOS 26.0, *) {
            let template = CPListTemplate(title: title, sections: [])
            template.headerGridButtons = []
            self.template = template
        } else {
            self.template = CPGridTemplate(title: title, gridButtons: [])
        }
    }

    func updateItems(items: [CPListItem], footerItems: [any CPListTemplateItem] = []) {
        DispatchQueue.main.async { [weak self, updateGeneration] in
            guard let self, updateGeneration == self.updateGeneration else { return }
            guard case .list = content else {
                assertionFailure("Attempted to update list items on a grid-backed CarPlayPaginatedListTemplate")
                return
            }
            content = .list(items, supportsInlinePagination: true)
            self.footerItems = footerItems
            scheduleUpdate()
        }
    }

    func updateItems(items: [any CPListTemplateItem], footerItems: [any CPListTemplateItem] = []) {
        DispatchQueue.main.async { [weak self, updateGeneration] in
            guard let self, updateGeneration == self.updateGeneration else { return }
            guard case .list = content else {
                assertionFailure("Attempted to update list items on a grid-backed CarPlayPaginatedListTemplate")
                return
            }
            content = .list(items, supportsInlinePagination: false)
            self.footerItems = footerItems
            scheduleUpdate()
        }
    }

    func updateGridButtons(gridButtons: [CPGridButton]) {
        DispatchQueue.main.async { [weak self, updateGeneration] in
            guard let self, updateGeneration == self.updateGeneration else { return }
            guard case .grid = content else {
                assertionFailure("Attempted to update grid buttons on a list-backed CarPlayPaginatedListTemplate")
                return
            }
            content = .grid(gridButtons)
            scheduleUpdate()
        }
    }

    /// Drops the updates still waiting their turn and the page buttons, for callers about to fill the
    /// template themselves.
    func prepareForPlaceholder() {
        updateGeneration += 1
        hasPendingUpdate = false
        updatePageButtons(.none)
    }

    private func scheduleUpdate() {
        guard !isWaitingForNextUpdate else {
            hasPendingUpdate = true
            return
        }
        hasPendingUpdate = false
        updateTemplate()

        guard minimumUpdateInterval > 0 else { return }
        isWaitingForNextUpdate = true
        DispatchQueue.main.asyncAfter(deadline: .now() + minimumUpdateInterval) { [weak self] in
            guard let self else { return }
            isWaitingForNextUpdate = false
            if hasPendingUpdate {
                scheduleUpdate()
            }
        }
    }

    func updateTemplate() {
        let totalItems = itemsCount
        let itemsPerPage = maximumItemsPerPage
        let maxPage = totalItems > 0 ? (totalItems - 1) / itemsPerPage : 0
        currentPage = min(currentPage, maxPage)

        let startIndex = min(currentPage * itemsPerPage, totalItems)
        let endIndex = min(startIndex + itemsPerPage, totalItems)
        let shouldUseInlinePagination = paginationStyle == .inline && supportsInlinePagination

        if shouldUseInlinePagination {
            var pageItems: [any CPListTemplateItem] = Array(listItems[startIndex ..< endIndex])
            if currentPage > 0 {
                pageItems.insert(inlinePreviousItem, at: 0)
            }
            if endIndex < totalItems {
                pageItems.insert(inlineNextItem, at: pageItems.endIndex)
            }
            applyListSections(sectionsAppendingFooter([CPListSection(items: pageItems)]))
            updatePageButtons(.none)
            return
        }

        updatePageButtons(PageButtons(hasPrevious: currentPage > 0, hasNext: endIndex < totalItems))

        switch content {
        case .list:
            let section = CPListSection(items: Array(listItems[startIndex ..< endIndex]))
            applyListSections(sectionsAppendingFooter([section]))
        case .grid:
            if #available(iOS 26.0, macOS 26.0, *), let listTemplate {
                listTemplate.updateSections(sectionsAppendingFooter([]))
                listTemplate.headerGridButtons = Array(gridButtons[startIndex ..< endIndex])
            } else {
                gridTemplate?.updateGridButtons(Array(gridButtons[startIndex ..< endIndex]))
            }
        }
    }

    private lazy var inlinePreviousItem: CPListItem = {
        let item = CPListItem(text: nil, detailText: nil)
        item.setImage(MaterialDesignIcons.arrowLeftIcon.carPlayIcon())
        item.handler = { [weak self] _, completion in
            self?.changePage(to: .previous)
            completion()
        }
        return item
    }()

    private lazy var inlineNextItem: CPListItem = {
        let item = CPListItem(text: nil, detailText: nil)
        item.setImage(MaterialDesignIcons.arrowRightIcon.carPlayIcon())
        item.handler = { [weak self] _, completion in
            self?.changePage(to: .next)
            completion()
        }
        return item
    }()

    private func applyListSections(_ sections: [CPListSection]) {
        guard let listTemplate else { return }
        if sectionsHaveIdenticalItems(listTemplate.sections, sections) {
            return
        }
        listTemplate.updateSections(sections)
    }

    private func sectionsHaveIdenticalItems(_ lhs: [CPListSection], _ rhs: [CPListSection]) -> Bool {
        let lhsItems = lhs.flatMap(\.items)
        let rhsItems = rhs.flatMap(\.items)
        guard lhsItems.count == rhsItems.count else { return false }
        return zip(lhsItems, rhsItems).allSatisfy { ($0.0 as AnyObject) === ($0.1 as AnyObject) }
    }

    private var footerSection: CPListSection? {
        footerItems.isEmpty ? nil : CPListSection(items: footerItems)
    }

    private func sectionsAppendingFooter(_ sections: [CPListSection]) -> [CPListSection] {
        guard let footerSection else { return sections }
        return sections + [footerSection]
    }

    private var listItems: [any CPListTemplateItem] {
        if case let .list(items, _) = content {
            items
        } else {
            []
        }
    }

    private var supportsInlinePagination: Bool {
        if case let .list(items, supportsInlinePagination) = content {
            supportsInlinePagination && items.allSatisfy { $0 is CPListItem }
        } else {
            false
        }
    }

    private var gridButtons: [CPGridButton] {
        if case let .grid(buttons) = content {
            buttons
        } else {
            []
        }
    }

    private var itemsCount: Int {
        switch content {
        case let .list(items, _):
            items.count
        case let .grid(buttons):
            buttons.count
        }
    }

    private var maximumItemsPerPage: Int {
        switch content {
        case let .list(items, supportsInlinePagination):
            var itemsPerPage = Int(CPListTemplate.maximumItemCount) - footerItems.count
            if paginationStyle == .inline, supportsInlinePagination, items.count > itemsPerPage {
                itemsPerPage -= 2
            }
            return itemsPerPage
        case .grid:
            if #available(iOS 26.0, macOS 26.0, *), listTemplate != nil {
                return Int(CPListTemplate.maximumHeaderGridButtonCount)
            } else {
                return Int(CPGridTemplateMaximumItems)
            }
        }
    }

    private func updatePageButtons(_ newPageButtons: PageButtons) {
        guard pageButtons != newPageButtons else { return }
        pageButtons = newPageButtons

        let buttons = barButtons(for: newPageButtons)
        if let listTemplate {
            listTemplate.trailingNavigationBarButtons = buttons
        } else {
            gridTemplate?.trailingNavigationBarButtons = buttons
        }
    }

    private func barButtons(for pageButtons: PageButtons) -> [CPBarButton] {
        guard pageButtons != .none else { return [] }
        return [
            pageButton(symbol: .arrowForward, direction: .next, isVisible: pageButtons.hasNext),
            pageButton(symbol: .arrowBackward, direction: .previous, isVisible: pageButtons.hasPrevious),
        ]
    }

    /// A hidden arrow keeps its space, so the other one doesn't move between pages.
    private func pageButton(symbol: SFSymbol, direction: PageDirection, isVisible: Bool) -> CPBarButton {
        let image = UIImage(systemSymbol: symbol)
        guard isVisible else {
            return CPBarButton(image: UIImage(size: image.size, color: UIColor.clear), handler: nil)
        }
        return CPBarButton(image: image) { [weak self] _ in
            self?.changePage(to: direction)
        }
    }

    func changePage(to: PageDirection) {
        var newCurrentPage = currentPage
        switch to {
        case .next:
            newCurrentPage += 1
        case .previous:
            newCurrentPage -= 1
        }
        guard newCurrentPage >= 0 else { return }
        currentPage = newCurrentPage
        updateTemplate()
    }
}
#endif
