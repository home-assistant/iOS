import Foundation
import HADashboardKit
import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The words the system's pages say in the app's language: every one is there, and the ones that
/// name something, count something or are one of a fixed set say it.
@MainActor
struct SystemPagesStringsAppTests {
    private let strings = DashboardSystemPagesStrings.app
    private typealias Words = L10n.NativeHome.SystemPages

    /// What a value of the words says as it stands: a sentence, a fixed set's words, the examples'.
    /// `nil` for a sentence with something to name or count, which the tests below make.
    private static func texts(of value: Any) -> [String]? {
        switch value {
        case let text as String: [text]
        case let words as [String: String]: Array(words.values)
        case let examples as [EntityIdExample]: examples.map(\.name) + examples.flatMap(\.parts.values)
        default: nil
        }
    }

    @Test func everyWordIsThere() {
        let groups: [(String, Any, Int)] = [
            ("backup", strings.backup, 252), ("core", strings.core, 126), ("machine", strings.machine, 151),
            ("tools", strings.tools, 138),
        ]
        var sentences = 0
        for (name, group, count) in groups {
            let children = Array(Mirror(reflecting: group).children)
            #expect(children.count == count, "\(name)")
            for child in children {
                guard let texts = Self.texts(of: child.value) else {
                    continue
                }
                sentences += 1
                #expect(!texts.isEmpty, "\(name).\(child.label ?? "") has no words")
                #expect(texts.allSatisfy { !$0.isEmpty }, "\(name).\(child.label ?? "") is empty")
                // A key that is not in the table comes back as the key itself.
                #expect(texts.allSatisfy { !$0.hasPrefix("native_home.") }, "\(name).\(child.label ?? "")")
            }
        }
        // The rest are the sentences that name or count something.
        #expect(sentences == 596)
    }

    @Test func theWordsAreTheAppsOwnAndReadOnce() {
        // Held by reference and built once: asked for again, they are the same words.
        let again = DashboardSystemPagesStrings.app
        #expect(strings === again)
        #expect(strings.backup.title == FrontendStrings.uiPanelConfigBackupCaption)
        #expect(strings.core.logsDownload == FrontendStrings.uiPanelConfigLogsDownloadLogs)
        #expect(
            strings.core.logsNoIssuesSearch("zha") == FrontendStrings
                .format(FrontendStrings.uiPanelConfigLogsNoIssuesSearch, ["term": "zha"])
        )
        #expect(strings.core.logsNoIssuesSearch("zha").contains("zha"))
        #expect(
            strings.core.logsFailedGetLogs("Core", "timeout") == FrontendStrings
                .format(FrontendStrings.uiPanelConfigLogsFailedGetLogs, ["provider": "Core", "error": "timeout"])
        )
        #expect(strings.machine.dataDiskExtra("32 GB", "S123").contains("S123"))
        #expect(strings.machine.dataDiskDescription("/dev/sda", 12).contains("12"))
        #expect(strings.tools.statisticsFixUnitsText1("Energy", "sensor.energy", "kWh", "Wh").contains("sensor.energy"))
        #expect(strings.tools.statisticsFixMeanTypeText1("Energy", "sensor.energy", "mean", "sum").contains("sum"))
        #expect(strings.backup.locationsAll(3).contains("3"))
        #expect(!strings.core.logsNoIssuesIntegration("ZHA").hasPrefix("native_home."))
        #expect(!strings.core.logsProviderNotAvailable("Host").hasPrefix("native_home."))
    }

    @Test func whatIsCountedIsSaidForOneAndForMany() {
        #expect(strings.backup.countAutomatic(1) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewBackupsAutomatic,
            ["count": 1]
        ))
        #expect(strings.backup.countAutomatic(4) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewBackupsAutomatic,
            ["count": 4]
        ))
        #expect(strings.backup.countManual(1) != strings.backup.countManual(2))
        #expect(strings.backup.countAppUpdate(1) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewBackupsAppUpdate,
            ["count": 1]
        ))
        #expect(strings.backup.keepBackups(3) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleCopiesBackups,
            ["count": 3]
        ))
        #expect(strings.backup.keepDays(1) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleCopiesDays,
            ["count": 1]
        ))
        #expect(strings.backup.locationsMany(2) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigBackupOverviewSettingsLocationsMany,
            ["count": 2]
        ))
        #expect(
            strings.backup.summaryLastSuccessful("an hour ago", 1)
                == FrontendStrings.format(
                    FrontendStrings.uiPanelConfigBackupOverviewSummaryLastSuccessfulBackupDescription,
                    ["relative_time": "an hour ago", "count": 1]
                )
        )
        #expect(
            strings.backup.summaryLastSuccessful("an hour ago", 2)
                == FrontendStrings.format(
                    FrontendStrings.uiPanelConfigBackupOverviewSummaryLastSuccessfulBackupDescription,
                    ["relative_time": "an hour ago", "count": 2]
                )
        )
        #expect(strings.backup.locationKeepsBackups(1) == Words.Backup.LocationKeepsBackups.one(1))
        #expect(strings.backup.locationKeepsBackups(3) == Words.Backup.LocationKeepsBackups.other(3))
        #expect(strings.backup.locationKeepsDays(1) == Words.Backup.LocationKeepsDays.one(1))
        #expect(strings.backup.locationKeepsDays(7) == Words.Backup.LocationKeepsDays.other(7))
        #expect(strings.tools.statisticsMultiDeleteText(1) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsMultiDeleteInfoText,
            ["statistic_count": 1]
        ))
        #expect(strings.tools.statisticsMultiDeleteText(5) == FrontendStrings.format(
            FrontendStrings.uiPanelConfigToolsTabsStatisticsMultiDeleteInfoText,
            ["statistic_count": 5]
        ))
    }

    @Test func whatABackupsPagesNameIsSaid() {
        #expect(
            strings.backup.agentError("NAS") == FrontendStrings
                .format(FrontendStrings.uiPanelConfigBackupOverviewAgentError, ["name": "NAS"])
        )
        #expect(strings.backup.agentError("NAS").contains("NAS"))
        #expect(strings.backup.appUpdateLoadError("timeout").contains("timeout"))
        #expect(strings.backup.appUpdateSaveError("timeout").contains("timeout"))
        #expect(strings.backup.customTimeDescription("04:45").contains("04:45"))
        #expect(strings.backup.scheduleTip("backup.create_automatic").contains("backup.create_automatic"))
        #expect(strings.backup.retentionFor("NAS").contains("NAS"))
    }

    @Test func theEmergencyKitIsWrittenInTheAppsLanguage() {
        let kit = strings.backup.emergencyKit
        #expect(kit.title == FrontendStrings.uiPanelConfigBackupEmergencyKitFileTitle)
        #expect(kit.encryptionKey == FrontendStrings.uiPanelConfigBackupDialogsDownloadEncryptionKey)
        #expect(kit.moreInfo("https://example.org").contains("https://example.org"))
        for text in [kit.title, kit.description, kit.date, kit.instance, kit.url, kit.encryptionKey] {
            #expect(!text.isEmpty)
            #expect(!text.hasPrefix("native_home."))
        }
    }

    @Test func theMCPServerSaysWhereItIsDocumented() {
        #expect(
            strings.core.mcpDescription("docs") == FrontendStrings
                .format(FrontendStrings.uiPanelConfigMcpDescription, ["documentation_link": "docs"])
        )
        #expect(strings.core.mcpDescription("docs").contains("docs"))
        #expect(strings.core.mcpDescriptionDisabled("docs").contains("docs"))
    }

    @Test func aScheduleIsSaidWithAndWithoutItsTime() {
        #expect(
            strings.backup.scheduleDaily(nil) == FrontendStrings
                .uiPanelConfigBackupOverviewSettingsScheduleOptimizedDaily
        )
        #expect(
            strings.backup.scheduleDaily("04:45") == FrontendStrings
                .format(FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleDaily, ["time": "04:45"])
        )
        #expect(
            strings.backup.scheduleDays("Mo, Tu", nil) == FrontendStrings
                .format(FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleOptimizedDays, ["days": "Mo, Tu"])
        )
        #expect(
            strings.backup.scheduleDays("Mo, Tu", "04:45") == FrontendStrings
                .format(
                    FrontendStrings.uiPanelConfigBackupOverviewSettingsScheduleDays,
                    ["days": "Mo, Tu", "time": "04:45"]
                )
        )
    }

    @Test func everyRestartActionHasItsWords() {
        #expect(RestartAction.allCases.map(strings.core.restartTitle) == [
            FrontendStrings.uiPanelConfigSystemDashboardRestartHomeassistant,
            FrontendStrings.uiDialogsRestartRebootTitle, FrontendStrings.uiDialogsRestartShutdownTitle,
            FrontendStrings.uiDialogsRestartRestartSafeModeTitle,
        ])
        #expect(
            strings.core.restartConfirmAction(.restart, false) == FrontendStrings
                .uiDialogsRestartRestartConfirmAction
        )
        #expect(
            strings.core.restartConfirmAction(.restartSafeMode, true) == FrontendStrings
                .uiDialogsRestartRestartConfirmActionBackup
        )
        #expect(strings.core.restartConfirmAction(.reboot, false) == FrontendStrings.uiPanelConfigDashboardReboot)
        #expect(
            strings.core.restartConfirmAction(.reboot, true) == FrontendStrings
                .uiDialogsRestartRebootConfirmActionBackup
        )
        #expect(
            strings.core.restartConfirmAction(.shutdown, false) == FrontendStrings
                .uiDialogsRestartShutdownConfirmAction
        )
        #expect(
            strings.core.restartConfirmAction(.shutdown, true) == FrontendStrings
                .uiDialogsRestartShutdownConfirmActionBackup
        )
        #expect(strings.core.restartFailed(.restartSafeMode) == strings.core.restartFailed(.restart))
        #expect(
            strings.core.restartHostActionProgress(.shutdown) == FrontendStrings
                .uiDialogsRestartShutdownActionToast
        )
        #expect(strings.core.restartHostActionProgress(.reboot) == FrontendStrings.uiDialogsRestartRebootActionToast)
        for action in RestartAction.allCases {
            #expect(!strings.core.restartDescription(action).isEmpty)
            #expect(!strings.core.restartConfirmTitle(action).isEmpty)
            #expect(!strings.core.restartConfirmDescription(action).isEmpty)
        }
    }

    @Test func theFixedSetsKeepTheirKeys() {
        #expect(Set(strings.backup.shortWeekdays.keys) == ["mon", "tue", "wed", "thu", "fri", "sat", "sun"])
        #expect(strings.backup.restoreStages.count == SystemPagesBackupStrings().restoreStages.count)
        #expect(Set(strings.core.entityIdParts.keys) == Set(SystemPagesCoreStrings().entityIdParts.keys))
        #expect(strings.core.entityIdExamples.map(\.parts.count) == [4, 5])
        #expect(strings.machine.mountUsages.keys.sorted() == ["backup", "media", "share"])
        #expect(strings.machine.mountTypes.keys.sorted() == ["cifs", "disk", "nfs"])
    }
}
