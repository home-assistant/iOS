import Foundation

/// The words of the developer tools and the discovery browsers of this folder, in English: the
/// frontend's (`src/translations/en.json`), key by key. A value with arguments is a function of
/// them.
public struct SystemPagesToolsStrings {
    // MARK: Common (`ui.common.*`)

    /// `ui.common.refresh`
    public var refresh = "Refresh"
    /// `ui.common.leave`
    public var leave = "Leave"
    /// `ui.common.stay`
    public var stay = "Stay"
    /// `ui.common.copied_clipboard`
    public var copiedClipboard = "Copied to clipboard"
    /// `ui.common.menu`
    public var menu = "Menu"
    /// `ui.common.search`
    public var search = "Search"

    // MARK: States (`ui.panel.config.tools.tabs.states.*`)

    /// `ui.panel.config.tools.tabs.states.title`
    public var statesTitle = "States"
    /// `ui.panel.config.tools.tabs.states.description1`
    public var statesDescription1 = "Set the current state representation of an entity within Home Assistant."
    /// `ui.panel.config.tools.tabs.states.description2`
    public var statesDescription2 =
        "If the entity belongs to a device, there will be no actual communication with that device."
    /// `ui.panel.config.tools.tabs.states.entity`
    public var statesEntity = "Entity"
    /// `ui.panel.config.tools.tabs.states.state`
    public var statesState = "State"
    /// `ui.panel.config.tools.tabs.states.current_state`
    public var statesCurrentState = "Current state"
    /// `ui.panel.config.tools.tabs.states.state_attributes`
    public var statesStateAttributes = "State attributes (YAML, optional)"
    /// `ui.panel.config.tools.tabs.states.set_state`
    public var statesSetState = "Set state"
    /// `ui.panel.config.tools.tabs.states.set_failed`
    public var statesSetFailed = "The state could not be set"
    /// `ui.panel.config.tools.tabs.states.discard_title`
    public var statesDiscardTitle = "Discard changes?"
    /// `ui.panel.config.tools.tabs.states.discard_text`
    public var statesDiscardText = "The state you were setting hasn't been set yet."
    /// `ui.panel.config.tools.tabs.states.search`
    public var statesSearch = "Search entities, states and attributes"
    /// `ui.panel.config.tools.tabs.states.no_matches`
    public var statesNoMatches = "No entities match"
    /// `ui.panel.config.tools.tabs.states.attribute`
    public var statesAttribute = "Attribute"
    /// `ui.panel.config.tools.tabs.states.attribute_filter_hint`
    public var statesAttributeFilterHint = "An attribute name or value, or name:value. * matches anything."
    /// `ui.panel.config.tools.tabs.states.copy_entity_id`
    public var statesCopyEntityId = "Copy entity ID"
    /// `ui.panel.config.tools.tabs.states.visual`
    public var statesVisual = "Visual"
    /// `ui.panel.config.tools.tabs.states.yaml`
    public var statesYAML = "YAML"
    /// `ui.panel.config.tools.tabs.states.history`
    public var statesHistory = "History"
    /// `ui.panel.config.tools.tabs.states.more_info` (`ui.common.more_info`)
    public var statesMoreInfo = "More info"
    /// `ui.panel.config.tools.tabs.states.last_updated`
    public var statesLastUpdated = "Last updated"
    /// `ui.panel.config.tools.tabs.states.last_changed`
    public var statesLastChanged = "Last changed"
    /// `ui.panel.config.tools.tabs.states.attributes`
    public var statesAttributes = "Attributes"
    /// `ui.dialogs.more_info_control.unavailable.not_found_title`
    public var statesNotFoundTitle = "Entity not found"
    /// `ui.dialogs.more_info_control.unavailable.not_found`
    public var statesNotFound =
        "Home Assistant doesn't know this entity. It might have been deleted, or its entity ID might have changed."

    // MARK: Discovery browsers (`ui.panel.config.{dhcp,ssdp,zeroconf}.*`, `ui.panel.config.network.discovery.*`)

    /// `ui.panel.config.network.discovery.dhcp`
    public var dhcpTitle = "DHCP browser"
    /// `ui.panel.config.dhcp.mac_address`
    public var dhcpMacAddress = "MAC address"
    /// `ui.panel.config.dhcp.hostname`
    public var dhcpHostname = "Hostname"
    /// `ui.panel.config.dhcp.ip_address`
    public var dhcpIPAddress = "IP address"
    /// `ui.panel.config.dhcp.no_devices_found`
    public var dhcpNoDevices = "No recent DHCP requests found; no matching discoveries detected"

    /// `ui.panel.config.network.discovery.ssdp`
    public var ssdpTitle = "SSDP browser"
    /// `ui.panel.config.ssdp.name`
    public var ssdpName = "Name"
    /// `ui.panel.config.ssdp.ssdp_st`
    public var ssdpSearchTarget = "Search Target (ST)"
    /// `ui.panel.config.ssdp.ssdp_location`
    public var ssdpLocation = "Device Description URL"
    /// `ui.panel.config.ssdp.ssdp_headers`
    public var ssdpHeaders = "SSDP Headers"
    /// `ui.panel.config.ssdp.upnp`
    public var ssdpUPnP = "Universal Plug and Play (UPnP)"
    /// `ui.panel.config.ssdp.discovery_information`
    public var ssdpDiscoveryInformation = "Discovery information"
    /// `ui.panel.config.ssdp.copy_to_clipboard`
    public var ssdpCopyToClipboard = "Copy to clipboard"
    /// `ui.panel.config.ssdp.no_devices_found`
    public var ssdpNoDevices = "No matching SSDP/UPnP discoveries found"
    /// `ui.panel.config.ssdp.show_raw_data`
    public var ssdpShowRawData = "Show raw data"
    /// `ui.panel.config.ssdp.raw_data_title`, with what the data is of: "Raw data: {key}"
    public var ssdpRawDataTitle: (_ key: String) -> String = { "Raw data: \($0)" }

    /// `ui.panel.config.network.discovery.zeroconf`
    public var zeroconfTitle = "Zeroconf browser"
    /// `ui.panel.config.zeroconf.name`
    public var zeroconfName = "Name"
    /// `ui.panel.config.zeroconf.type`
    public var zeroconfType = "Type"
    /// `ui.panel.config.zeroconf.port`
    public var zeroconfPort = "Port"
    /// `ui.panel.config.zeroconf.ip_addresses`
    public var zeroconfIPAddresses = "IP addresses"
    /// `ui.panel.config.zeroconf.properties`
    public var zeroconfProperties = "Properties"
    /// `ui.panel.config.zeroconf.discovery_information`
    public var zeroconfDiscoveryInformation = "Discovery information"
    /// `ui.panel.config.zeroconf.copy_to_clipboard`
    public var zeroconfCopyToClipboard = "Copy to clipboard"
    /// `ui.panel.config.zeroconf.no_devices_found`
    public var zeroconfNoDevices = "No matching Zeroconf discoveries found"

    // MARK: Statistics (`ui.panel.config.tools.tabs.statistics.*`)

    /// `ui.common.delete`
    public var delete = "Delete"
    /// `ui.common.back`
    public var back = "Back"
    /// `ui.panel.config.tools.tabs.statistics.title`
    public var statisticsTitle = "Statistics"
    /// `ui.panel.config.tools.tabs.statistics.no_issue`
    public var statisticsNoIssue = "No issue"
    /// `ui.panel.config.tools.tabs.statistics.data_table.no_statistics`
    /// (`ui.components.statistics_charts.no_statistics_found`)
    public var statisticsNone = "No statistics found."
    /// `ui.panel.config.tools.tabs.statistics.data_table.statistic_id`
    public var statisticsStatisticId = "Statistic ID"
    /// `ui.panel.config.tools.tabs.statistics.data_table.statistics_unit`
    public var statisticsUnit = "Statistics unit"
    /// `ui.panel.config.tools.tabs.statistics.data_table.source`
    public var statisticsSource = "Source"
    /// `ui.panel.config.tools.tabs.statistics.data_table.issue`
    public var statisticsIssue = "Issue"
    /// `ui.panel.config.tools.tabs.statistics.data_table.select_all_issues`
    public var statisticsSelectAllIssues = "Select all with issues"
    /// `ui.components.subpage-data-table.enter_selection_mode`
    public var statisticsEnterSelection = "Enter selection mode"
    /// `ui.components.subpage-data-table.exit_selection_mode`
    public var statisticsExitSelection = "Exit selection mode"
    /// `ui.components.subpage-data-table.select_all`
    public var statisticsSelectAll = "Select all"
    /// `ui.components.subpage-data-table.select_none`
    public var statisticsSelectNone = "Select none"
    /// `ui.panel.config.tools.tabs.statistics.issues.units_changed`
    public var statisticsIssueUnitsChanged: (_ metadataUnit: String, _ stateUnit: String) -> String = {
        "The unit of this entity changed from '\($0)' to '\($1)'."
    }

    /// `ui.panel.config.tools.tabs.statistics.issues.mean_type_changed`
    public var statisticsIssueMeanTypeChanged: (_ metadata: String, _ state: String) -> String = {
        "The mean type of this entity changed from '\($0)' to '\($1)'."
    }

    /// `ui.panel.config.tools.tabs.statistics.issues.state_class_removed`
    public var statisticsIssueStateClassRemoved = "This entity no longer has a state class"
    /// `ui.panel.config.tools.tabs.statistics.issues.entity_not_recorded`
    public var statisticsIssueEntityNotRecorded = "This entity is excluded from being recorded."
    /// `ui.panel.config.tools.tabs.statistics.issues.entity_no_longer_recorded`
    public var statisticsIssueEntityNoLongerRecorded = "This entity is no longer being recorded."
    /// `ui.panel.config.tools.tabs.statistics.issues.no_state`
    public var statisticsIssueNoState = "There is no state available for this entity."
    /// `ui.panel.config.tools.tabs.statistics.mean_type.0`
    public var statisticsMeanTypeNone = "None"
    /// `ui.panel.config.tools.tabs.statistics.mean_type.1`
    public var statisticsMeanTypeArithmetic = "Arithmetic"
    /// `ui.panel.config.tools.tabs.statistics.mean_type.2`
    public var statisticsMeanTypeCircular = "Circular"
    /// `ui.panel.config.tools.tabs.statistics.delete_selected`
    public var statisticsDeleteSelected = "Delete selected statistics"
    /// `ui.panel.config.tools.tabs.statistics.multi_delete.title`
    public var statisticsMultiDeleteTitle = "Delete selected statistics"
    /// `ui.panel.config.tools.tabs.statistics.multi_delete.info_text`
    public var statisticsMultiDeleteText: (_ count: Int) -> String = { count in
        "Do you want to permanently delete the long term statistics "
            + (count == 1 ? "of this entity" : "of \(count) entities") + " from your database?"
    }

    /// `ui.panel.config.tools.tabs.statistics.adjust_sum`
    public var statisticsAdjustSum = "Adjust sum"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.fix`
    public var statisticsFix = "Fix issue"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.info`
    public var statisticsInfo = "Info"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.clearing_failed`
    public var statisticsClearingFailed = "Clearing the statistics failed"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.clearing_timeout_title`
    public var statisticsClearingTimeoutTitle = "Clearing not done yet"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.clearing_timeout_text`
    public var statisticsClearingTimeoutText =
        "The clearing of the statistics took longer than expected, it might take longer for the issue to disappear."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.no_support.title`
    public var statisticsFixNoSupportTitle = "Fix issue"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.no_support.info_text_1`
    public var statisticsFixNoSupportText = "Fixing this issue is not supported yet."

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.no_state.title`
    public var statisticsFixNoStateTitle = "Entity has no state"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.no_state.info_text_1`
    public var statisticsFixNoStateText1: (_ name: String, _ statisticId: String) -> String = {
        "'\($0)' (\($1)) has no state at the moment, if this is an orphaned entity, you may want to delete the "
            + "long term statistics of it from your database."
    }

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.no_state.info_text_2` (and
    /// `state_class_removed.info_text_6`, `mean_type_changed.info_text_3`)
    public var statisticsFixDeleteQuestion: (_ statisticId: String) -> String = {
        "Do you want to permanently delete the long term statistics of \($0) from your database?"
    }

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.entity_not_recorded.title`
    public var statisticsFixNotRecordedTitle = "Entity is not recorded"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.entity_not_recorded.info_text_1`
    public var statisticsFixNotRecordedText1: (_ name: String, _ statisticId: String) -> String = {
        "State changes of '\($0)' (\($1)) are not recorded, therefore, we cannot track long term statistics for it."
    }

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.entity_not_recorded.info_text_2` (and
    /// `entity_no_longer_recorded.info_text_2`)
    public var statisticsFixExcludedText = "You probably excluded this entity, or have just included some entities."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.entity_not_recorded.info_text_3_link`
    public var statisticsFixRecorderLink = "See the Recorder documentation for more information."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.entity_no_longer_recorded.title`
    public var statisticsFixNoLongerRecordedTitle = "Entity is no longer recorded"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.entity_no_longer_recorded.info_text_1`
    public var statisticsFixNoLongerRecordedText1: (_ name: String, _ statisticId: String) -> String = {
        "We have generated statistics for '\($0)' (\($1)) in the past, but state changes of this entity are no "
            + "longer recorded, therefore, we cannot track long term statistics for it anymore."
    }

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.entity_no_longer_recorded.info_text_4`
    public var statisticsFixNoLongerRecordedText4 =
        "If you no longer wish to keep the long term statistics recorded in the past, you may delete them now."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.state_class_removed.title`
    public var statisticsFixStateClassTitle = "The entity no longer has a state class"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.state_class_removed.info_text_1`
    public var statisticsFixStateClassText1: (_ name: String, _ statisticId: String) -> String = {
        "We have generated statistics for '\($0)' (\($1)) in the past, but it no longer has a state class, "
            + "therefore, we cannot track long term statistics for it anymore."
    }

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.state_class_removed.info_text_2`
    public var statisticsFixStateClassText2 =
        "Statistics cannot be generated until this entity has a supported state class."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.state_class_removed.info_text_3`
    public var statisticsFixStateClassText3 =
        "If the state class was previously provided by an integration, this might be a bug. Please report an issue."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.state_class_removed.info_text_4`
    public var statisticsFixStateClassText4 = "If you previously set the state class yourself, please correct it."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.state_class_removed.info_text_4_link`
    public var statisticsFixStateClassLink =
        "The different state classes and when to use which can be found in the developer documentation."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.state_class_removed.info_text_5`
    public var statisticsFixStateClassText5 =
        "If the state class has permanently been removed, you may want to delete the long term statistics of it "
            + "from your database."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.units_changed.title`
    public var statisticsFixUnitsTitle = "The unit has changed"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.units_changed.update`
    public var statisticsFixUnitsUpdate: (_ metadataUnit: String, _ stateUnit: String) -> String = {
        "Update the unit of the historic statistic values from '\($0)' to '\($1)', without converting."
    }

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.units_changed.clear`
    public var statisticsFixUnitsClear = "Delete all old statistic data for this entity"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.units_changed.how_to_fix`
    public var statisticsFixUnitsHowTo = "How do you want to fix this issue?"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.units_changed.info_text_1`
    public var statisticsFixUnitsText1: (
        _ name: String,
        _ statisticId: String,
        _ currentUnit: String,
        _ previousUnit: String
    ) -> String = {
        "The unit of '\($0)' (\($1)) changed to '\($2)' which can't be converted to the previously stored unit, "
            + "'\($3)'."
    }

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.units_changed.info_text_2`
    public var statisticsFixUnitsText2 =
        "If the historic statistic values have a wrong unit, you can update the units of the old values. The "
            + "values will not be updated."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.units_changed.info_text_3`
    public var statisticsFixUnitsText3 =
        "Otherwise you can choose to delete all historic statistic values, and start over."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.mean_type_changed.title`
    public var statisticsFixMeanTypeTitle = "The mean type has changed"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.mean_type_changed.info_text_1`
    public var statisticsFixMeanTypeText1: (
        _ name: String,
        _ statisticId: String,
        _ metadata: String,
        _ state: String
    ) -> String = {
        "The mean type of '\($0)' (\($1)) changed from '\($2)' to '\($3)'."
    }

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.mean_type_changed.info_text_2`
    public var statisticsFixMeanTypeText2 =
        "Statistics cannot be generated until the old statistics are deleted, or the mean type matches the old "
            + "statistics data again."

    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.title`
    public var statisticsAdjustTitle = "Adjust a statistic"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.no_statistics_found`
    public var statisticsAdjustNone = "No statistics found for this period."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.info_text_1`
    public var statisticsAdjustInfo =
        "Sometimes the statistics end up being incorrect for a specific point in time. This can mess up your "
            + "beautiful graphs! Select a time below to find the bad moment and adjust the data."
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.pick_a_time`
    public var statisticsAdjustPickATime = "Pick a time"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.statistic_values`
    public var statisticsAdjustValues = "Statistic values"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.statistic`
    public var statisticsAdjustStatistic = "Statistic:"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.start`
    public var statisticsAdjustStart = "Start"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.end`
    public var statisticsAdjustEnd = "End"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.new_value`
    public var statisticsAdjustNewValue = "New value"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.adjust`
    public var statisticsAdjustAdjust = "Adjust"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.outliers`
    public var statisticsAdjustOutliers = "Outliers"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.sum_adjusted`
    public var statisticsAdjustDone = "Statistic sum adjusted"
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.error_sum_adjusted`
    public var statisticsAdjustFailed: (_ message: String) -> String = { "Error adjusting sum: \($0)" }
    /// `ui.panel.config.tools.tabs.statistics.fix_issue.adjust_sum.error_loading_statistics`
    public var statisticsAdjustLoadFailed: (_ message: String) -> String = { "Error loading statistics: \($0)" }

    /// `ui.panel.config.tools.tabs.statistics.clear_range.title`
    public var statisticsClearRangeTitle = "Delete statistics in a time range"
    /// `ui.panel.config.tools.tabs.statistics.clear_range.info_text`
    public var statisticsClearRangeInfo: (_ name: String) -> String = {
        "Delete the statistics of \($0) between the start and end time. Use this to remove bad measurements from "
            + "your graphs. Deleted statistics cannot be restored."
    }

    /// `ui.panel.config.tools.tabs.statistics.clear_range.invalid_range`
    public var statisticsClearRangeInvalid = "The end time must be after the start time."
    /// `ui.panel.config.tools.tabs.statistics.clear_range.no_statistics_found`
    public var statisticsClearRangeNone = "No statistics found for this period."
    /// `ui.panel.config.tools.tabs.statistics.clear_range.deleted`
    public var statisticsClearRangeDeleted = "Statistics deleted"
    /// `ui.components.date-range-picker.start_date`
    public var statisticsRangeStart = "Start date"
    /// `ui.components.date-range-picker.end_date`
    public var statisticsRangeEnd = "End date"

    public init() {}
}

public extension SystemPagesToolsStrings {
    /// A mean type in words (`ui.panel.config.tools.tabs.statistics.mean_type.*`).
    func meanType(_ type: StatisticMeanType) -> String {
        switch type {
        case .none, .unknown: statisticsMeanTypeNone
        case .arithmetic: statisticsMeanTypeArithmetic
        case .circular: statisticsMeanTypeCircular
        }
    }

    /// An issue as the statistics' list says it (`ui.panel.config.tools.tabs.statistics.issues.*`);
    /// one this version does not know is said by its type.
    func issue(_ issue: StatisticIssue) -> String {
        switch issue.type {
        case .unitsChanged: statisticsIssueUnitsChanged(issue.metadataUnit ?? "", issue.stateUnit ?? "")
        case .meanTypeChanged:
            statisticsIssueMeanTypeChanged(meanType(issue.metadataMeanType), meanType(issue.stateMeanType))
        case .stateClassRemoved: statisticsIssueStateClassRemoved
        case .entityNotRecorded: statisticsIssueEntityNotRecorded
        case .entityNoLongerRecorded: statisticsIssueEntityNoLongerRecorded
        case .noState: statisticsIssueNoState
        case .unknown: issue.rawType
        }
    }
}
