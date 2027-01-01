import HADashboardUIKit
import SwiftUI

/// The steps of a flow as pages of the navigation stack it is shown in, each pushed over the one
/// before: the system's transition, back button and swipe take the user between them.
///
/// The model says how many pages there are. Every page follows it on its own, as what a pushed page is
/// made with is not made again when the page under it is.
public struct PushedSteps<Model: ObservableObject, Step: View>: View {
    @ObservedObject private var model: Model
    private let index: Int
    private let count: (Model) -> Int
    private let onBack: (Model, Int) -> Void
    private let step: (Int) -> Step

    /// - Parameters:
    ///   - count: How many pages there are: one at least, which is the one shown in place.
    ///   - onBack: The user went back, and this many pages are left.
    ///   - step: The page at a place. It is asked for a page that is gone while that one slides away.
    public init(
        model: Model,
        count: @escaping (Model) -> Int,
        onBack: @escaping (Model, Int) -> Void,
        @ViewBuilder step: @escaping (Int) -> Step
    ) {
        self.init(model: model, index: 0, count: count, onBack: onBack, step: step)
    }

    private init(
        model: Model,
        index: Int,
        count: @escaping (Model) -> Int,
        onBack: @escaping (Model, Int) -> Void,
        step: @escaping (Int) -> Step
    ) {
        self.model = model
        self.index = index
        self.count = count
        self.onBack = onBack
        self.step = step
    }

    public var body: some View {
        step(index)
            .navigationDestination(isPresented: Binding(
                get: { count(model) > index + 1 },
                set: { isPresented in
                    if !isPresented, count(model) > index + 1 {
                        onBack(model, index + 1)
                    }
                }
            )) {
                // Erased, as it is a page inside a page of the same type.
                AnyView(PushedSteps(model: model, index: index + 1, count: count, onBack: onBack, step: step))
            }
    }
}

#Preview {
    let model = DashboardDataEntryFlowModel(start: .config(handler: "demo")) { _ in .success(.null) }
    return NavigationStack {
        PushedSteps(model: model, count: { $0.pages.count }, onBack: { $0.goBack(to: $1) }) { index in
            Text(verbatim: "Page \(index + 1)")
        }
    }
}
