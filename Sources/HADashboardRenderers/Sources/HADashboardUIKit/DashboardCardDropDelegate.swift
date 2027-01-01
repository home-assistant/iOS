import SwiftUI

/// Follows a card dragged over its view.
struct DashboardCardDropDelegate: DropDelegate {
    let drag: DashboardCardDrag
    let arrangement: DashboardCardArrangement
    let mover: DashboardCardMover
    let animation: Animation?

    func validateDrop(info: DropInfo) -> Bool {
        drag.takes(info.itemProviders(for: [.text]))
    }

    func dropUpdated(info: DropInfo) -> DropProposal? {
        drag.move(to: info.location, from: arrangement, animation: animation)
        return DropProposal(operation: .move)
    }

    func dropExited(info: DropInfo) {
        withAnimation(animation) {
            drag.leave()
        }
    }

    func performDrop(info: DropInfo) -> Bool {
        guard let move = drag.drop(on: arrangement, view: mover.viewPath), mover.canPerform(move) else {
            withAnimation(animation) {
                drag.finish()
            }
            return false
        }
        Task {
            await mover.perform(move)
            withAnimation(animation) {
                drag.finish()
            }
        }
        return true
    }
}
