import HADashboardUIKit
import SwiftUI

/// A pipeline the editor is opened on: an existing one to change, or a draft to make a new one from
/// (a blank one, or the copy of another).
struct DashboardAssistPipelineEdit: Identifiable {
    let id = UUID()
    /// The pipeline that is changed; `nil` for one that is made.
    let pipelineId: String?
    /// What the editor starts from; `nil` for a new pipeline with the frontend's defaults.
    let draft: AssistPipelineDraft?
}
