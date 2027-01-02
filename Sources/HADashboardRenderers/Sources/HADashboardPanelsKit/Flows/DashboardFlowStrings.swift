import Foundation

/// The words of the pages that run data entry flows that are the frontend's own, not the
/// integrations': its buttons, titles and what it says when the server has nothing to say. English
/// by default, as the frontend writes them (`ui.panel.config.integrations.config_flow.*`,
/// `ui.dialogs.options_flow.*`, `ui.dialogs.repair_flow.*`).
public struct DashboardFlowStrings: Sendable {
    public var submit = "Submit"
    public var next = "Next"
    public var close = "Close"
    public var finish = "Finish"
    public var cancel = "Cancel"
    /// The title of a step that failed to load, or a flow the server refused.
    public var error = "Error"
    /// What is said when the server answered with an error and no message.
    public var failed = "Something went wrong. Try again."
    /// `config_flow.external_step.open_site`.
    public var openWebsite = "Open website"
    /// `config_flow.external_step.description`.
    public var externalDescription = "This step requires you to visit an external website to be completed."
    /// `config_flow.created_config`, `%@` being what was made.
    public var createdConfig = "Created configuration for %@."
    /// `config_flow.device_name`, of a device the flow added.
    public var deviceName = "Device name"
    /// `ui.components.area-picker.area`.
    public var area = "Area"
    /// `config_flow.error_saving_device`, `%@` being what the server said.
    public var deviceNotSaved = "Error updating device: %@"
    /// `config_flow.error_saving_entity`, `%@` being what the server said.
    public var entityNotSaved = "Error updating entity: %@"
    /// `options_flow.success.description`.
    public var optionsSaved = "Options successfully saved."
    /// `repair_flow.success.description`.
    public var repaired = "The issue is repaired!"
    /// `config_flow.aborted`: the title once a flow stopped.
    public var aborted = "Aborted"
    /// `options_flow.form.header`: an options flow's title when its step has none.
    public var optionsTitle = "Options"
    /// `repair_flow.form.header`: a repair's title when its step has none.
    public var repairTitle = "Repair issue"
    /// `config_flow.progress_description` style title while the server works.
    public var inProgress = "In progress"
    /// Under a form some of whose required fields are empty.
    public var requiredFieldsMissing = "Not all required fields are filled in."
    /// Under a form whose step shows a preview, which has no native version yet.
    public var previewUnavailable = "This step's preview has no native version yet."
    /// `config.integrations.add_integration`.
    public var addIntegration = "Add integration"
    /// `config.helpers.picker.create_helper`.
    public var createHelper = "Create helper"
    /// `config.integrations.config_entry.configure`.
    public var configure = "Configure"
    public var noResults = "No integrations found"

    public init() {}
}
