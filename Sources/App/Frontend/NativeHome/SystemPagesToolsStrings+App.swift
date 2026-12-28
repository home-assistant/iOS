import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.SystemPages.Tools

extension SystemPagesToolsStrings {
    /// The developer tools' and the discovery browsers' words in the user's language, from the app's translations.
    static var app: SystemPagesToolsStrings {
        var strings = SystemPagesToolsStrings()
        strings.refresh = FrontendStrings.uiCommonRefresh
        strings.leave = FrontendStrings.uiCommonLeave
        strings.stay = FrontendStrings.uiCommonStay
        strings.copiedClipboard = FrontendStrings.uiCommonCopiedClipboard
        strings.menu = FrontendStrings.uiCommonMenu
        strings.search = FrontendStrings.uiComponentsDataTableSearch
        strings.statesTitle = FrontendStrings.uiPanelConfigToolsTabsStatesTitle
        strings.statesDescription1 = FrontendStrings.uiPanelConfigToolsTabsStatesDescription1
        strings.statesDescription2 = FrontendStrings.uiPanelConfigToolsTabsStatesDescription2
        strings.statesEntity = FrontendStrings.uiPanelConfigToolsTabsStatesEntity
        strings.statesState = FrontendStrings.uiPanelConfigToolsTabsStatesState
        strings.statesCurrentState = FrontendStrings.uiPanelConfigToolsTabsStatesCurrentState
        strings.statesStateAttributes = FrontendStrings.uiPanelConfigToolsTabsStatesStateAttributes
        strings.statesSetState = FrontendStrings.uiPanelConfigToolsTabsStatesSetState
        strings.statesSetFailed = FrontendStrings.uiPanelConfigToolsTabsStatesSetFailed
        strings.statesDiscardTitle = FrontendStrings.uiPanelConfigToolsTabsStatesDiscardTitle
        strings.statesDiscardText = FrontendStrings.uiPanelConfigToolsTabsStatesDiscardText
        strings.statesSearch = FrontendStrings.uiPanelConfigToolsTabsStatesSearch
        strings.statesNoMatches = FrontendStrings.uiPanelConfigToolsTabsStatesNoMatches
        strings.statesAttribute = FrontendStrings.uiPanelConfigToolsTabsStatesAttribute
        strings.statesAttributeFilterHint = FrontendStrings.uiPanelConfigToolsTabsStatesAttributeFilterHint
        strings.statesCopyEntityId = FrontendStrings.uiPanelConfigToolsTabsStatesCopyEntityId
        strings.statesVisual = FrontendStrings.uiPanelConfigToolsTabsStatesVisual
        strings.statesYAML = FrontendStrings.uiPanelConfigToolsTabsStatesYaml
        strings.statesHistory = FrontendStrings.uiPanelConfigToolsTabsStatesHistory
        strings.statesMoreInfo = FrontendStrings.uiCommonMoreInfo
        strings.statesLastUpdated = FrontendStrings.uiDialogsMoreInfoControlLastUpdated
        strings.statesLastChanged = FrontendStrings.uiDialogsMoreInfoControlLastChanged
        strings.statesAttributes = FrontendStrings.uiPanelConfigToolsTabsStatesAttributes
        strings.statesNotFoundTitle = FrontendStrings.uiDialogsMoreInfoControlUnavailableNotFoundTitle
        strings.statesNotFound = FrontendStrings.uiDialogsMoreInfoControlUnavailableNotFound
        strings.dhcpTitle = FrontendStrings.uiPanelConfigNetworkDiscoveryDhcp
        strings.dhcpMacAddress = FrontendStrings.uiPanelConfigDhcpMacAddress
        strings.dhcpHostname = FrontendStrings.uiPanelConfigDhcpHostname
        strings.dhcpIPAddress = FrontendStrings.uiPanelConfigDhcpIpAddress
        strings.dhcpNoDevices = FrontendStrings.uiPanelConfigDhcpNoDevicesFound
        strings.ssdpTitle = FrontendStrings.uiPanelConfigNetworkDiscoverySsdp
        strings.ssdpName = FrontendStrings.uiPanelConfigSsdpName
        strings.ssdpSearchTarget = FrontendStrings.uiPanelConfigSsdpSsdpSt
        strings.ssdpLocation = FrontendStrings.uiPanelConfigSsdpSsdpLocation
        strings.ssdpHeaders = FrontendStrings.uiPanelConfigSsdpSsdpHeaders
        strings.ssdpUPnP = FrontendStrings.uiPanelConfigSsdpUpnp
        strings.ssdpDiscoveryInformation = FrontendStrings.uiPanelConfigSsdpDiscoveryInformation
        strings.ssdpCopyToClipboard = FrontendStrings.uiPanelConfigSsdpCopyToClipboard
        strings.ssdpNoDevices = FrontendStrings.uiPanelConfigSsdpNoDevicesFound
        strings.ssdpShowRawData = FrontendStrings.uiPanelConfigSsdpShowRawData
        strings.ssdpRawDataTitle = { Words.ssdpRawDataTitle($0) }
        strings.zeroconfTitle = FrontendStrings.uiPanelConfigNetworkDiscoveryZeroconf
        strings.zeroconfName = FrontendStrings.uiPanelConfigZeroconfName
        strings.zeroconfType = FrontendStrings.uiPanelConfigZeroconfType
        strings.zeroconfPort = FrontendStrings.uiPanelConfigZeroconfPort
        strings.zeroconfIPAddresses = FrontendStrings.uiPanelConfigZeroconfIpAddresses
        strings.zeroconfProperties = FrontendStrings.uiPanelConfigZeroconfProperties
        strings.zeroconfDiscoveryInformation = FrontendStrings.uiPanelConfigZeroconfDiscoveryInformation
        strings.zeroconfCopyToClipboard = FrontendStrings.uiPanelConfigZeroconfCopyToClipboard
        strings.zeroconfNoDevices = FrontendStrings.uiPanelConfigZeroconfNoDevicesFound
        strings.delete = FrontendStrings.uiCommonDelete
        strings.back = FrontendStrings.uiCommonBack
        strings.statisticsTitle = FrontendStrings.uiPanelConfigToolsTabsStatisticsTitle
        strings.statisticsNoIssue = FrontendStrings.uiPanelConfigToolsTabsStatisticsNoIssue
        strings.statisticsNone = FrontendStrings.uiComponentsStatisticsChartsNoStatisticsFound
        strings.statisticsStatisticId = FrontendStrings.uiPanelConfigToolsTabsStatisticsDataTableStatisticId
        strings.statisticsUnit = FrontendStrings.uiPanelConfigToolsTabsStatisticsDataTableStatisticsUnit
        strings.statisticsSource = FrontendStrings.uiPanelConfigToolsTabsStatisticsDataTableSource
        strings.statisticsIssue = FrontendStrings.uiPanelConfigToolsTabsStatisticsDataTableIssue
        strings.statisticsSelectAllIssues = FrontendStrings.uiPanelConfigToolsTabsStatisticsDataTableSelectAllIssues
        strings.statisticsEnterSelection = FrontendStrings.uiComponentsSubpageDataTableEnterSelectionMode
        strings.statisticsExitSelection = FrontendStrings.uiComponentsSubpageDataTableExitSelectionMode
        strings.statisticsSelectAll = FrontendStrings.uiComponentsSubpageDataTableSelectAll
        strings.statisticsSelectNone = FrontendStrings.uiComponentsSubpageDataTableSelectNone
        strings.statisticsIssueUnitsChanged = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsIssuesUnitsChanged,
            ["metadata_unit": $0, "state_unit": $1]
        ) }
        strings.statisticsIssueMeanTypeChanged = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsIssuesMeanTypeChanged,
            ["metadata_mean_type": $0, "state_mean_type": $1]
        ) }
        strings.statisticsIssueStateClassRemoved = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsIssuesStateClassRemoved
        strings.statisticsIssueEntityNotRecorded = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsIssuesEntityNotRecorded
        strings.statisticsIssueEntityNoLongerRecorded = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsIssuesEntityNoLongerRecorded
        strings.statisticsIssueNoState = FrontendStrings.uiPanelConfigToolsTabsStatisticsIssuesNoState
        strings.statisticsMeanTypeNone = Words.statisticsMeanTypeNone
        strings.statisticsMeanTypeArithmetic = Words.statisticsMeanTypeArithmetic
        strings.statisticsMeanTypeCircular = Words.statisticsMeanTypeCircular
        strings.statisticsDeleteSelected = FrontendStrings.uiPanelConfigToolsTabsStatisticsDeleteSelected
        strings.statisticsMultiDeleteTitle = FrontendStrings.uiPanelConfigToolsTabsStatisticsMultiDeleteTitle
        strings.statisticsMultiDeleteText = {
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigToolsTabsStatisticsMultiDeleteInfoText,
                ["statistic_count": $0]
            )
        }
        strings.statisticsAdjustSum = FrontendStrings.uiPanelConfigToolsTabsStatisticsAdjustSum
        strings.statisticsFix = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueFix
        strings.statisticsInfo = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueInfo
        strings.statisticsClearingFailed = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueClearingFailed
        strings.statisticsClearingTimeoutTitle = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueClearingTimeoutTitle
        strings.statisticsClearingTimeoutText = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueClearingTimeoutText
        strings.statisticsFixNoSupportTitle = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueNoSupportTitle
        strings.statisticsFixNoSupportText = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueNoSupportInfoText1
        strings.statisticsFixNoStateTitle = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueNoStateTitle
        strings.statisticsFixNoStateText1 = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueNoStateInfoText1,
            ["name": $0, "statistic_id": $1]
        ) }
        strings.statisticsFixDeleteQuestion = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueNoStateInfoText2,
            ["statistic_id": $0]
        ) }
        strings.statisticsFixNotRecordedTitle = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueEntityNotRecordedTitle
        strings.statisticsFixNotRecordedText1 = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueEntityNotRecordedInfoText1,
            ["name": $0, "statistic_id": $1]
        ) }
        strings.statisticsFixExcludedText = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueEntityNotRecordedInfoText2
        strings.statisticsFixRecorderLink = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueEntityNotRecordedInfoText3Link
        strings.statisticsFixNoLongerRecordedTitle = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueEntityNoLongerRecordedTitle
        strings.statisticsFixNoLongerRecordedText1 = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueEntityNoLongerRecordedInfoText1,
            ["name": $0, "statistic_id": $1]
        ) }
        strings.statisticsFixNoLongerRecordedText4 = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueEntityNoLongerRecordedInfoText4
        strings.statisticsFixStateClassTitle = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueStateClassRemovedTitle
        strings.statisticsFixStateClassText1 = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueStateClassRemovedInfoText1,
            ["name": $0, "statistic_id": $1]
        ) }
        strings.statisticsFixStateClassText2 = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueStateClassRemovedInfoText2
        strings.statisticsFixStateClassText3 = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueStateClassRemovedInfoText3
        strings.statisticsFixStateClassText4 = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueStateClassRemovedInfoText4
        strings.statisticsFixStateClassLink = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueStateClassRemovedInfoText4Link
        strings.statisticsFixStateClassText5 = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueStateClassRemovedInfoText5
        strings.statisticsFixUnitsTitle = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueUnitsChangedTitle
        strings.statisticsFixUnitsUpdate = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueUnitsChangedUpdate,
            ["metadata_unit": $0, "state_unit": $1]
        ) }
        strings.statisticsFixUnitsClear = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueUnitsChangedClear
        strings.statisticsFixUnitsHowTo = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueUnitsChangedHowToFix
        strings.statisticsFixUnitsText1 = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueUnitsChangedInfoText1,
            ["name": $0, "statistic_id": $1, "current_unit": $2, "previous_unit": $3]
        ) }
        strings.statisticsFixUnitsText2 = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueUnitsChangedInfoText2
        strings.statisticsFixUnitsText3 = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueUnitsChangedInfoText3
        strings.statisticsFixMeanTypeTitle = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueMeanTypeChangedTitle
        strings.statisticsFixMeanTypeText1 = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueMeanTypeChangedInfoText1,
            ["name": $0, "statistic_id": $1, "metadata_mean_type": $2, "state_mean_type": $3]
        ) }
        strings.statisticsFixMeanTypeText2 = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueMeanTypeChangedInfoText2
        strings.statisticsAdjustTitle = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumTitle
        strings.statisticsAdjustNone = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumNoStatisticsFound
        strings.statisticsAdjustInfo = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumInfoText1
        strings.statisticsAdjustPickATime = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumPickATime
        strings.statisticsAdjustValues = FrontendStrings
            .uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumStatisticValues
        strings.statisticsAdjustStatistic = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumStatistic
        strings.statisticsAdjustStart = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumStart
        strings.statisticsAdjustEnd = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumEnd
        strings.statisticsAdjustNewValue = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumNewValue
        strings.statisticsAdjustAdjust = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumAdjust
        strings.statisticsAdjustOutliers = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumOutliers
        strings.statisticsAdjustDone = FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumSumAdjusted
        strings.statisticsAdjustFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumErrorSumAdjusted,
            ["message": $0]
        ) }
        strings.statisticsAdjustLoadFailed = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsFixIssueAdjustSumErrorLoadingStatistics,
            ["message": $0]
        ) }
        strings.statisticsClearRangeTitle = FrontendStrings.uiPanelConfigToolsTabsStatisticsClearRangeTitle
        strings.statisticsClearRangeInfo = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsClearRangeInfoText,
            ["name": $0]
        ) }
        strings.statisticsClearRangeInvalid = FrontendStrings.uiPanelConfigToolsTabsStatisticsClearRangeInvalidRange
        strings.statisticsClearRangeNone = FrontendStrings.uiPanelConfigToolsTabsStatisticsClearRangeNoStatisticsFound
        strings.statisticsClearRangeDeleted = FrontendStrings.uiPanelConfigToolsTabsStatisticsClearRangeDeleted
        strings.statisticsRangeStart = FrontendStrings.uiComponentsDateRangePickerStartDate
        strings.statisticsRangeEnd = FrontendStrings.uiComponentsDateRangePickerEndDate
        return strings
    }
}
