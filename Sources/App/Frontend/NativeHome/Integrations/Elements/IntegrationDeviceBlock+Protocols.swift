import HADashboardPanelsKit
import Shared

extension IntegrationDeviceBlock {
    /// The frontend writes these in English in every language (`ha-device-info-zha`,
    /// `mqtt/device-actions.ts`).
    enum Verbatim {
        static let zigbeeInfo = "Zigbee info"
        static let lqi = "LQI"
        static let rssi = "RSSI"
        static let mqttInfo = "MQTT Info"
    }

    // MARK: Zigbee (`ha-device-info-zha`, `zha/device-actions.ts`)

    /// - Parameter lastSeen: when the device was last heard, as the page writes it; `nil` when it
    ///   is not known.
    static func zha(_ device: ZHADevice, lastSeen: String?) -> IntegrationDeviceBlock {
        var rows: [IntegrationDeviceInfoRow] = []
        if device.deviceType != .greenPower {
            rows.append(IntegrationDeviceInfoRow(
                label: FrontendStrings.uiPanelConfigZhaDevicePageNwk,
                value: device.formattedNWK ?? ""
            ))
        } else if let sourceId = device.greenPowerSourceId {
            rows.append(IntegrationDeviceInfoRow(
                label: FrontendStrings.uiPanelConfigZhaDevicePageSrcId,
                value: sourceId
            ))
        } else {
            rows.append(IntegrationDeviceInfoRow(
                label: FrontendStrings.uiPanelConfigZhaDevicePageIeee,
                value: device.ieee
            ))
        }
        let unknown = FrontendStrings.uiDialogsZhaDeviceInfoUnknown
        rows += [
            IntegrationDeviceInfoRow(
                label: FrontendStrings.uiPanelConfigZhaVisualizationDeviceType,
                value: ZHAWords.deviceType(device.deviceType)
            ),
            IntegrationDeviceInfoRow(label: Verbatim.lqi, value: number(device.lqi) ?? unknown),
            IntegrationDeviceInfoRow(label: Verbatim.rssi, value: number(device.rssi) ?? unknown),
            IntegrationDeviceInfoRow(label: FrontendStrings.uiDialogsZhaDeviceInfoLastSeen, value: lastSeen ?? unknown),
            IntegrationDeviceInfoRow(
                label: FrontendStrings.uiDialogsZhaDeviceInfoPowerSource,
                value: device.powerSource.flatMap { $0.isEmpty ? nil : $0 } ?? unknown
            ),
        ]
        if device.quirkApplied {
            rows.append(IntegrationDeviceInfoRow(
                label: FrontendStrings.uiDialogsZhaDeviceInfoQuirk,
                value: device.quirkClass ?? ""
            ))
        }
        let actions = ZHADeviceAction.actions(for: device).map { action in
            let kind: IntegrationDeviceBlockAction.Kind = switch action {
            case .reconfigure: .sheet(.zhaReconfigure(device))
            case .remove: .removeZHADevice(ieee: device.ieee)
            case .add, .manage, .viewNetwork: .link(address: action.address(for: device) ?? "")
            }
            return IntegrationDeviceBlockAction(
                id: "zha.\(action.rawValue)",
                title: ZHAWords.deviceAction(action),
                symbol: action.symbol,
                isWarning: action.isWarning,
                kind: kind
            )
        }
        return IntegrationDeviceBlock(id: .zha, title: Verbatim.zigbeeInfo, rows: rows, actions: actions)
    }

    /// The frontend writes a figure the device did not report (`0` as much as none) as unknown.
    private static func number(_ value: Double?) -> String? {
        guard let value, value != 0 else {
            return nil
        }
        return value.rounded() == value ? String(Int(value)) : String(value)
    }

    // MARK: Z-Wave (`ha-device-info-zwave_js`, `zwave_js/device-actions.ts`, `device-alerts.ts`)

    static func zwaveJS(
        _ state: IntegrationZWaveJSDeviceState,
        deviceId: String,
        hasLock: Bool
    ) -> IntegrationDeviceBlock {
        var rows: [IntegrationDeviceInfoRow] = []
        if let node = state.node {
            if state.hasMultipleEntries {
                rows.append(IntegrationDeviceInfoRow(
                    label: FrontendStrings.uiPanelConfigZwaveJsCommonSource,
                    value: state.entryTitle
                ))
            }
            rows.append(IntegrationDeviceInfoRow(
                label: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoNodeId,
                value: String(node.nodeId)
            ))
            if !node.isControllerNode {
                let security: String = if let highest = node.highestSecurityClass, highest != .unknown {
                    ZWaveJSWords.securityClass(highest)
                } else if node.isSecure == false {
                    FrontendStrings.uiPanelConfigZwaveJsSecurityClassesNoneTitle
                } else {
                    FrontendStrings.uiPanelConfigZwaveJsDeviceInfoUnknown
                }
                rows += [
                    IntegrationDeviceInfoRow(
                        label: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoNodeReady,
                        value: node.isReady ? FrontendStrings.uiCommonYes : FrontendStrings.uiCommonNo
                    ),
                    IntegrationDeviceInfoRow(
                        label: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoHighestSecurity,
                        value: security
                    ),
                    IntegrationDeviceInfoRow(
                        label: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoZwavePlus,
                        value: node.zwavePlusVersion.flatMap { $0 == 0 ? nil : $0 }
                            .map { FrontendStrings.format(
                                FrontendStrings.uiPanelConfigZwaveJsDeviceInfoZwavePlusVersion,
                                ["version": String($0)]
                            ) } ?? FrontendStrings.uiCommonNo
                    ),
                ]
            }
        }
        let waiting = state.provisioningEntry.flatMap { $0.nodeId == nil ? $0 : nil }
        let offered = ZWaveJSDeviceAction.actions(
            node: state.node,
            isWaitingProvisioning: waiting != nil,
            hasLock: hasLock
        )
        let actions = offered.compactMap { action -> IntegrationDeviceBlockAction? in
            let kind: IntegrationDeviceBlockAction.Kind? = switch action {
            case .addNode: .sheet(.zwaveAddNode(entryId: state.entryId, longRangeSupported: state.supportsLongRange))
            case .deviceConfig: .link(address: action.address(deviceId: deviceId, entryId: state.entryId) ?? "")
            case .reinterview: .sheet(.zwaveReinterview)
            case .refreshValues: .sheet(.zwaveRefreshValues)
            case .rebuildRoutes: .sheet(.zwaveRebuildRoutes)
            case .nodeStatistics: .sheet(.zwaveStatistics)
            case .remove: .sheet(.zwaveRemove(entryId: state.entryId))
            case .hardResetController: .sheet(.zwaveHardReset(entryId: state.entryId))
            case .unprovision: .unprovisionZWaveDevice(entryId: state.entryId, dsk: waiting?.dsk ?? "")
            // No native version: the lock's credentials, and the firmware update.
            case .manageCredentials, .updateFirmware: nil
            }
            return kind.map {
                IntegrationDeviceBlockAction(
                    id: "zwave_js.\(action.rawValue)",
                    title: ZWaveJSWords.deviceAction(action),
                    symbol: action.symbol,
                    isWarning: action.isWarning,
                    kind: $0
                )
            }
        }
        let alerts = ZWaveJSDeviceAlerts
            .alerts(
                from: state.alerts,
                customConfiguration: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoCustomDeviceConfig
            )
            .map(IntegrationDeviceAlert.init(comment:))
        return IntegrationDeviceBlock(
            id: .zwaveJS,
            title: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoZwaveInfo,
            alerts: alerts,
            rows: rows,
            actions: actions
        )
    }

    // MARK: Matter (`ha-device-info-matter`, `matter/device-actions.ts`)

    /// - Parameters:
    ///   - diagnostics: what the device's node says of itself; `nil` when it could not be read.
    ///   - isBridged: whether the device is reached through another, which is offered nothing.
    ///   - lockEntityId: the device's lock entity, whose users "Manage access" opens.
    static func matter(
        _ diagnostics: MatterNodeDiagnostics?,
        isBridged: Bool,
        isThreadLoaded: Bool,
        lockEntityId: String?
    ) -> IntegrationDeviceBlock {
        var rows: [IntegrationDeviceInfoRow] = []
        if let diagnostics, !isBridged {
            rows += [
                IntegrationDeviceInfoRow(
                    label: FrontendStrings.uiPanelConfigMatterDeviceInfoNodeId,
                    value: diagnostics.nodeIdText
                ),
                IntegrationDeviceInfoRow(
                    label: FrontendStrings.uiPanelConfigMatterDeviceInfoNetworkType,
                    value: MatterWords.networkType(diagnostics.networkType)
                ),
                IntegrationDeviceInfoRow(
                    label: FrontendStrings.uiPanelConfigMatterDeviceInfoNodeType,
                    value: MatterWords.nodeType(diagnostics.nodeType)
                ),
            ]
            if let name = diagnostics.networkName {
                rows.append(IntegrationDeviceInfoRow(
                    label: FrontendStrings.uiPanelConfigMatterDeviceInfoNetworkName,
                    value: name
                ))
            }
            if let address = diagnostics.macAddress {
                rows.append(IntegrationDeviceInfoRow(
                    label: FrontendStrings.uiPanelConfigMatterDeviceInfoMacAddress,
                    value: address
                ))
            }
            rows.append(IntegrationDeviceInfoRow(
                label: FrontendStrings.uiPanelConfigMatterDeviceInfoIpAdresses,
                value: diagnostics.ipAddresses.joined(separator: "\n")
            ))
        }
        let actions = MatterDeviceAction
            .actions(
                isBridged: isBridged,
                diagnostics: diagnostics,
                isThreadLoaded: isThreadLoaded,
                hasLock: lockEntityId != nil
            )
            .compactMap { action -> IntegrationDeviceBlockAction? in
                let kind: IntegrationDeviceBlockAction.Kind? = switch action {
                case .openCommissioningWindow: .sheet(.matterOpenCommissioningWindow)
                case .manageFabrics: .sheet(.matterManageFabrics)
                case .reinterview: .sheet(.matterReinterview)
                case .viewThreadNetwork: .link(address: "/config/thread")
                case .ping: .sheet(.matterPing)
                case .manageLock: lockEntityId.map { .sheet(.matterManageLock(entityId: $0)) }
                }
                return kind.map {
                    IntegrationDeviceBlockAction(
                        id: "matter.\(action.rawValue)",
                        title: MatterWords.deviceAction(action),
                        symbol: action.symbol,
                        kind: $0
                    )
                }
            }
        return IntegrationDeviceBlock(
            id: .matter,
            title: FrontendStrings.uiPanelConfigMatterDeviceInfoMatterInfo,
            rows: rows,
            actions: actions
        )
    }

    // MARK: MQTT (`mqtt/device-actions.ts`)

    static func mqtt() -> IntegrationDeviceBlock {
        IntegrationDeviceBlock(id: .mqtt, title: FrontendStrings.uiPanelConfigMqttTitle, actions: [
            IntegrationDeviceBlockAction(
                id: "mqtt.debug_info",
                title: Verbatim.mqttInfo,
                symbol: .infoCircle,
                kind: .sheet(.mqttDebugInfo)
            ),
        ])
    }
}
