import Foundation

/// The words of the profile's leftovers: customising the sidebar (`ui.sidebar.*`) and setting up a
/// multi-factor authentication module (`ui.panel.profile.mfa_setup.*`).
public struct DashboardsProfileStrings: Sendable {
    /// `ui.sidebar.edit_sidebar`.
    public var editSidebar = "Edit sidebar"
    /// `ui.sidebar.edit_subtitle`.
    public var editSubtitle = "Synced on all devices"
    /// `ui.sidebar.default`, written after the name of the panel the user opens on.
    public var defaultSuffix = "default"
    public var resetToDefaults = "Reset to defaults"
    public var resetConfirmation = "Are you sure you want to reset the sidebar to its default configuration? "
        + "This will restore the original order and visibility of all panels."
    /// The header of the panels that do not show.
    public var hidden = "Hidden"
    /// What the button of a panel that shows is called, for assistive technologies
    /// (`ui.components.items-display-editor.hide`).
    public var hide: @Sendable (_ label: String) -> String = { "Hide \($0)" }
    /// `ui.components.items-display-editor.show`.
    public var show: @Sendable (_ label: String) -> String = { "Show \($0)" }

    /// `mfa_setup.title_aborted`.
    public var mfaTitleAborted = "Aborted"
    /// `mfa_setup.title_success`.
    public var mfaTitleSuccess = "Success!"
    /// `mfa_setup.step_done`.
    public var mfaStepDone: @Sendable (_ step: String) -> String = { "Setup done for \($0)" }
    public var mfaSubmit = "Submit"
    /// What is said when a step could not be sent and the server gave no reason.
    public var mfaUnknownError = "Unknown error occurred"

    public init() {}
}
