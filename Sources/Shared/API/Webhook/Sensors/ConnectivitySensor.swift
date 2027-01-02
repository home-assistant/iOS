import Foundation
import PromiseKit
#if os(iOS)
import CoreTelephony
#endif

final class ConnectivitySensorUpdateSignaler: SensorProviderUpdateSignaler, SensorObserver {
    private var isObserving = false
    private var isObservingAddresses = false
    let signal: () -> Void

    #if DEBUG
    /// Used for unit test to identify when observation is ready
    var notifyObservation: (() -> Void)?
    #endif

    init(signal: @escaping () -> Void) {
        self.signal = signal
        Current.sensors.register(observer: self)
    }

    @objc private func connectivityDidChange(_ note: Notification) {
        signal()
    }

    /// An address on its own changing refreshes every sensor of every server, which is only worth it for the
    /// one sensor that reports addresses. Checked when it arrives as well as when observing starts, because
    /// the selection can change in between.
    @objc private func wifiAddressesDidChange(_ note: Notification) {
        guard Current.sensors.isEnabledForAnyServer(uniqueID: WebhookSensorId.connectivityIPAddress.rawValue) else {
            return
        }
        signal()
    }

    /// Watches for a change of network while any of the connectivity sensors is wanted, and for a change of
    /// the Wi-Fi addresses on their own, which doesn't count as one, only while the IP address sensor is.
    private func observe(addresses: Bool) {
        setObservingAddresses(addresses)

        guard !isObserving else { return }
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(connectivityDidChange(_:)),
            name: Current.connectivity.connectivityDidChangeNotification(),
            object: nil
        )
        isObserving = true

        #if DEBUG
        notifyObservation?()
        #endif
    }

    private func stopObserving() {
        setObservingAddresses(false)

        guard isObserving else { return }
        NotificationCenter.default.removeObserver(
            self,
            name: Current.connectivity.connectivityDidChangeNotification(),
            object: nil
        )
        isObserving = false
    }

    private func setObservingAddresses(_ value: Bool) {
        guard value != isObservingAddresses else { return }
        if value {
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(wifiAddressesDidChange(_:)),
                name: Current.connectivity.wifiAddressesDidChangeNotification(),
                object: nil
            )
        } else {
            NotificationCenter.default.removeObserver(
                self,
                name: Current.connectivity.wifiAddressesDidChangeNotification(),
                object: nil
            )
        }
        isObservingAddresses = value
    }

    func sensorContainer(_ container: SensorContainer, didUpdate update: SensorObserverUpdate) {
        update.sensors.done { [weak self] sensors in
            let activeRelatedSensors = sensors.filter({ sensor in
                sensor.UniqueID == WebhookSensorId.connectivitySSID.rawValue ||
                    sensor.UniqueID == WebhookSensorId.connectivityBSID.rawValue ||
                    sensor.UniqueID == WebhookSensorId.connectivityIPAddress.rawValue ||
                    sensor.UniqueID == WebhookSensorId.connectivityConnectionType.rawValue
            })

            let activeSensors = activeRelatedSensors.filter({ sensor in
                Current.sensors.isEnabledForAnyServer(sensor: sensor)
            })

            if activeSensors.isEmpty {
                self?.stopObserving()
            } else {
                let wantsAddresses = activeSensors.contains {
                    $0.UniqueID == WebhookSensorId.connectivityIPAddress.rawValue
                }
                self?.observe(addresses: wantsAddresses)
            }
        }
    }

    func sensorContainer(
        _ container: SensorContainer,
        didSignalForUpdateBecause reason: SensorContainerUpdateReason,
        lastUpdate: SensorObserverUpdate?
    ) {
        /* no-op */
    }
}

public class ConnectivitySensor: SensorProvider {
    public enum ConnectivityError: Error {
        case unsupportedPlatform
        case noCarriers
    }

    public static let simIDPrefix = "connectivity_sim_"

    public let request: SensorProviderRequest
    public required init(request: SensorProviderRequest) {
        self.request = request
    }

    public func sensors() -> Promise<[WebhookSensor]> {
        #if !os(watchOS)
        let sensors: Promise<[WebhookSensor]> = firstly { () -> Guarantee<[Result<[WebhookSensor]>]> in
            var sensors = [Promise<[WebhookSensor]>]()

            sensors.append(ssid())
            sensors.append(connectionType())
            #if !(targetEnvironment(macCatalyst) || os(macOS))
            sensors.append(cellularProviders())
            #endif

            return when(resolved: sensors)
        }.map { [self] sensors -> [WebhookSensor] in
            let resolved = sensors.compactMap { (result: Result<[WebhookSensor]>) -> [WebhookSensor]? in
                if case let .fulfilled(value) = result {
                    return value
                } else {
                    return nil
                }
            }.flatMap { $0 }

            // Read here, once everything asynchronous above has finished, and not when the run started: runs
            // overlap, the container numbers each by when it began, and an older run that finishes last would
            // otherwise carry an address from before the newer one's and be sent over it.
            return resolved + ipAddress()
        }

        // Set up our observer
        let _: ConnectivitySensorUpdateSignaler = request.dependencies.updateSignaler(for: self)

        return sensors
        #else
        return .init(error: ConnectivityError.unsupportedPlatform)
        #endif
    }

    #if !os(watchOS)

    private func ssid() -> Promise<[WebhookSensor]> {
        guard Current.connectivity.hasWiFi() else {
            return .init(error: ConnectivityError.unsupportedPlatform)
        }

        return Guarantee<NetworkState> { seal in
            Task {
                await seal(Current.connectivity.currentNetworkState())
            }
        }.map { networkState in
            [
                with(WebhookSensor(name: "SSID", uniqueID: WebhookSensorId.connectivitySSID.rawValue)) { sensor in
                    if let ssid = networkState.ssid {
                        sensor.State = ssid
                        sensor.Icon = "mdi:wifi"
                    } else {
                        sensor.State = "Not Connected"
                        sensor.Icon = "mdi:wifi-off"
                    }
                },
                with(WebhookSensor(name: "BSSID", uniqueID: WebhookSensorId.connectivityBSID.rawValue)) { sensor in
                    if let bssid = networkState.bssid {
                        sensor.State = bssid.formattedBSSID
                        sensor.Icon = "mdi:wifi-star"
                    } else {
                        sensor.State = "Not Connected"
                        sensor.Icon = "mdi:wifi-off"
                    }
                },
            ]
        }
    }

    /// The device's own Wi-Fi addresses. A sensor of its own rather than attributes of the SSID one, so each
    /// server opts in to receiving them separately: the SSID sensor's opt-in predates this data.
    ///
    /// Nothing at all where the device can never produce it: macBridge only names the interface for display, not
    /// by the BSD name addresses are read under, so a Mac would be offered a switch for an entity that never
    /// reports an address.
    private func ipAddress() -> [WebhookSensor] {
        #if targetEnvironment(macCatalyst) || os(macOS)
        return []
        #else
        guard Current.connectivity.hasWiFi() else { return [] }

        // While no server wants it the sensor is still listed, so there is a switch to turn on, but nothing
        // is read: every refresh of the connectivity sensors goes through here, and what is read is kept
        // in the container's sensor list until it is redacted for each server.
        guard Current.connectivity.isWiFiAddressReportingEnabled() else {
            return [
                with(WebhookSensor(
                    name: "IP Address",
                    uniqueID: WebhookSensorId.connectivityIPAddress.rawValue
                )) { sensor in
                    sensor.State = "unavailable"
                    sensor.Icon = "mdi:ip-network-outline"
                },
            ]
        }

        let addresses = Current.connectivity.wifiIPAddresses()
        return [
            with(WebhookSensor(
                name: "IP Address",
                uniqueID: WebhookSensorId.connectivityIPAddress.rawValue
            )) { sensor in
                if let primary = addresses.ipv4 ?? addresses.ipv6.first {
                    sensor.State = primary
                    sensor.Icon = "mdi:ip-network"
                } else if addresses.isConnected {
                    // Up, but with nothing to report yet or only a link-local address: still connected.
                    sensor.State = "No Address"
                    sensor.Icon = "mdi:ip-network-outline"
                } else {
                    sensor.State = "Not Connected"
                    sensor.Icon = "mdi:wifi-off"
                }

                // Always sent, empty when there is no such address, so Home Assistant drops a stale one.
                var attributes = [String: Any]()
                if let ipv4 = addresses.ipv4 {
                    attributes["IPv4 Address"] = ipv4
                }
                if !addresses.ipv6.isEmpty {
                    attributes["IPv6 Addresses"] = addresses.ipv6
                }
                sensor.Attributes = attributes
            },
        ]
        #endif
    }

    #endif

    #if !os(watchOS)

    private func connectionType() -> Promise<[WebhookSensor]> {
        let simple = Current.connectivity.simpleNetworkType()

        return .value([
            with(WebhookSensor(
                name: "Connection Type",
                uniqueID: WebhookSensorId.connectivityConnectionType.rawValue
            )) { sensor in
                sensor.State = simple.description
                sensor.Icon = simple.icon

                var attributes = Current.connectivity.networkAttributes()

                if case .cellular = simple {
                    let cellular = Current.connectivity.cellularNetworkType()
                    attributes["Cellular Technology"] = cellular.description
                }

                sensor.Attributes = attributes
            },
        ])
    }

    #if !(targetEnvironment(macCatalyst) || os(macOS))
    private func cellularProviders() -> Promise<[WebhookSensor]> {
        let networkInfo = Current.connectivity.telephonyCarriers()
        let radioTech = Current.connectivity.telephonyRadioAccessTechnology()

        if let networkInfo {
            return when(fulfilled: networkInfo.map {
                carrierSensor(
                    carrier: $0.value,
                    radioTech: radioTech?[$0.key],
                    key: $0.key
                )
            })
        } else {
            return .init(error: ConnectivityError.noCarriers)
        }
    }

    private func carrierSensor(
        carrier: CTCarrier,
        radioTech: String?,
        key: String
    ) -> Guarantee<WebhookSensor> {
        let sensor: WebhookSensor

        let id = key.last ?? "?"
        sensor = WebhookSensor(
            name: "SIM \(id)",
            uniqueID: "\(Self.simIDPrefix)\(id)",
            icon: "mdi:sim",
            state: "Unknown"
        )

        sensor.State = carrier.carrierName ?? "N/A"
        sensor.Attributes = [
            "Carrier ID": key,
            "Carrier Name": carrier.carrierName ?? "N/A",
            "Mobile Country Code": carrier.mobileCountryCode ?? "N/A",
            "Mobile Network Code": carrier.mobileNetworkCode ?? "N/A",
            "ISO Country Code": carrier.isoCountryCode ?? "N/A",
            "Allows VoIP": carrier.allowsVOIP,
        ]

        if let radioTech {
            sensor.Attributes?["Current Radio Technology"] = Self.getRadioTechName(radioTech)
        }

        return .value(sensor)
    }

    static func getRadioTechName(_ radioTech: String) -> String? {
        switch radioTech {
        case CTRadioAccessTechnologyGPRS:
            return "General Packet Radio Service (GPRS)"
        case CTRadioAccessTechnologyEdge:
            return "Enhanced Data rates for GSM Evolution (EDGE)"
        case CTRadioAccessTechnologyCDMA1x:
            return "Code Division Multiple Access (CDMA 1X)"
        case CTRadioAccessTechnologyWCDMA:
            return "Wideband Code Division Multiple Access (WCDMA)"
        case CTRadioAccessTechnologyHSDPA:
            return "High Speed Downlink Packet Access (HSDPA)"
        case CTRadioAccessTechnologyHSUPA:
            return "High Speed Uplink Packet Access (HSUPA)"
        case CTRadioAccessTechnologyCDMAEVDORev0:
            return "Code Division Multiple Access Evolution-Data Optimized Revision 0 (CDMA EV-DO Rev. 0)"
        case CTRadioAccessTechnologyCDMAEVDORevA:
            return "Code Division Multiple Access Evolution-Data Optimized Revision A (CDMA EV-DO Rev. A)"
        case CTRadioAccessTechnologyCDMAEVDORevB:
            return "Code Division Multiple Access Evolution-Data Optimized Revision B (CDMA EV-DO Rev. B)"
        case CTRadioAccessTechnologyeHRPD:
            return "High Rate Packet Data (HRPD)"
        case CTRadioAccessTechnologyLTE:
            return "Long-Term Evolution (LTE)"
        default:
            switch radioTech {
            case CTRadioAccessTechnologyNR:
                return "5G"
            case CTRadioAccessTechnologyNRNSA:
                return "5G Non-Standalone"
            default: return nil
            }
        }
    }
    #endif
    #endif
}
