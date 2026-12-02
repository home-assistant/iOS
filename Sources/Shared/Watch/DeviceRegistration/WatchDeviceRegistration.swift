import Foundation

/// The watch's own `mobile_app` registration with one server: the webhook it reports through as a
/// device of its own, separate from the paired iPhone's registration that `ConnectionInfo` mirrors.
public struct WatchDeviceRegistration: Codable, Equatable {
    public var webhookID: String
    public var webhookSecret: String?
    public var cloudhookURL: URL?
    public var registeredAt: Date
    /// The enablement each sensor was last registered with, keyed by unique ID. Only
    /// `register_sensor` carries enablement to Home Assistant, so a sensor whose switch changed
    /// since — or that isn't in here at all — needs registering before its state is sent.
    public var registeredSensorEnablement: [String: Bool]
    /// The `device_name` last sent; `nil` for a registration made before it was tracked.
    public var deviceName: String?
    public var registeredAppVersion: String?
    public var appVersion: String?
    public var model: String?
    public var osVersion: String?

    public init(
        webhookID: String,
        webhookSecret: String?,
        cloudhookURL: URL?,
        registeredAt: Date,
        registeredSensorEnablement: [String: Bool] = [:],
        deviceName: String? = nil,
        registeredAppVersion: String? = nil,
        appVersion: String? = nil,
        model: String? = nil,
        osVersion: String? = nil
    ) {
        self.webhookID = webhookID
        self.webhookSecret = webhookSecret
        self.cloudhookURL = cloudhookURL
        self.registeredAt = registeredAt
        self.registeredSensorEnablement = registeredSensorEnablement
        self.deviceName = deviceName
        self.registeredAppVersion = registeredAppVersion
        self.appVersion = appVersion
        self.model = model
        self.osVersion = osVersion
    }

    public func describesDevice(of identity: WatchDeviceIdentity) -> Bool {
        appVersion == identity.appVersion && model == identity.model && osVersion == identity.osVersion
    }

    public mutating func recordDevice(of identity: WatchDeviceIdentity) {
        deviceName = identity.deviceName
        appVersion = identity.appVersion
        model = identity.model
        osVersion = identity.osVersion
    }

    public var webhookPath: String {
        "api/webhook/\(webhookID)"
    }

    /// The secretbox key for this registration, derived the same way as the phone's.
    public func webhookSecretBytes(version: Version) -> [UInt8]? {
        ConnectionInfo.webhookSecretBytes(secret: webhookSecret, version: version)
    }
}
