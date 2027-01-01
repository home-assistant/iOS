import Foundation

/// The words of the system's pages, the developer tools and the discovery browsers of this
/// folder, in English unless the host hands translations in through
/// ``EnvironmentValues/dashboardSystemPagesStrings``. The English is the frontend's
/// (`src/translations/en.json`), key by key; a value with arguments is a function of them.
///
/// Held by reference, as the pages' other words are, so that a page does not carry them on its
/// stack. Each group of pages has its words in a struct of its own.
public final class DashboardSystemPagesStrings {
    /// Backups: the overview, a backup's details, the settings and the dialogs.
    public var backup = SystemPagesBackupStrings()
    /// The core's settings: the home's information, logs, restart, system information, entity id
    /// format, AI, labs.
    public var core = SystemPagesCoreStrings()
    /// The machine: network, storage, hardware.
    public var machine = SystemPagesMachineStrings()
    /// The developer tools and the discovery browsers.
    public var tools = SystemPagesToolsStrings()

    public init() {}
}
