import CryptoKit
import Foundation
#if canImport(IOKit)
import IOKit
import IOKit.ps
#endif
#if os(iOS)
import UIKit
#endif
#if os(watchOS)
import WatchKit
#endif
#if os(macOS)
import AppKit
import SystemConfiguration
#endif

public struct DeviceScreen {
    var identifier: String
    var name: String
}

/// Wrapper around UIDevice/WKInterfaceDevice
public class DeviceWrapper {
    public lazy var batteryNotificationCenter = DeviceWrapperBatteryNotificationCenter()

    public lazy var batteries: () -> [DeviceBattery] = {
        #if targetEnvironment(macCatalyst) || os(macOS)
        let blob = IOPSCopyPowerSourcesInfo().takeRetainedValue()
        let powerSources = IOPSCopyPowerSourcesList(blob).takeRetainedValue() as [CFTypeRef]

        return powerSources
            .map { IOPSGetPowerSourceDescription(blob, $0).takeUnretainedValue() }
            .compactMap { $0 as? [String: Any] }
            .map { DeviceBattery(powerSourceDescription: $0) }
        #elseif os(iOS)
        return [DeviceBattery(device: UIDevice.current)]
        #elseif os(watchOS)
        return [DeviceBattery(device: WKInterfaceDevice.current())]
        #endif
    }

    public lazy var isLowPowerMode: () -> Bool = {
        ProcessInfo.processInfo.isLowPowerModeEnabled
    }

    public lazy var volumes: () -> [URLResourceKey: Int64]? = {
        #if os(iOS) || os(macOS)
        return try? URL(fileURLWithPath: NSHomeDirectory()).resourceValues(forKeys: [
            .volumeAvailableCapacityForImportantUsageKey,
            .volumeAvailableCapacityKey,
            .volumeAvailableCapacityForOpportunisticUsageKey,
            .volumeTotalCapacityKey,
        ]).allValues.mapValues {
            if let int = $0 as? Int64 {
                return int
            }
            if let int = $0 as? Int {
                return Int64(int)
            }
            return 0
        }
        #elseif os(watchOS)
        return nil
        #endif
    }

    public lazy var identifierForVendor: () -> String? = {
        #if os(iOS)
        return UIDevice.current.identifierForVendor?.uuidString
        #elseif os(watchOS)
        return WKInterfaceDevice.current().identifierForVendor?.uuidString
        #elseif os(macOS)
        return MacDeviceIdentifier.current
        #endif
    }

    public lazy var inspecificModel: () -> String = {
        #if targetEnvironment(macCatalyst) || os(macOS)
        // UIDevice returns 'iPad' on Mac, so we hard-code it
        return "Mac"
        #elseif os(iOS)
        return UIDevice.current.model
        #elseif os(watchOS)
        return WKInterfaceDevice.current().model
        #endif
    }

    public lazy var deviceName: () -> String = {
        #if targetEnvironment(macCatalyst) || os(macOS)
        return Current.macBridge.deviceName
        #elseif os(visionOS)
        // Since after iOS 16 device name is same as model
        return "Apple Vision Pro"
        #elseif os(iOS)
        return UIDevice.current.name
        #elseif os(watchOS)
        return WKInterfaceDevice.current().name
        #elseif os(macOS)
        return SCDynamicStoreCopyComputerName(nil, nil) as String? ?? "Mac"
        #endif
    }

    public lazy var systemName: () -> String = {
        #if targetEnvironment(macCatalyst) || os(macOS)
        // UIDevice returns 'iOS' on Mac, so we hard-code it
        return "macOS"
        #elseif os(visionOS)
        return "visionOS"
        #elseif os(iOS)
        // iOS
        return UIDevice.current.systemName
        #elseif os(watchOS)
        // watchOS
        return WKInterfaceDevice.current().systemName
        #endif
    }

    public lazy var systemVersion: () -> String = {
        #if os(iOS)
        if Current.isMac {
            // Catalyst on 11.0 (at least 20A5354i) reports "14.0" to `UIDevice`
            let version = ProcessInfo.processInfo.operatingSystemVersion
            return "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        } else {
            return UIDevice.current.systemVersion
        }
        #elseif os(watchOS)
        return WKInterfaceDevice.current().systemVersion
        #elseif os(macOS)
        let version = ProcessInfo.processInfo.operatingSystemVersion
        return "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        #endif
    }

    static func sysctlModel() -> String {
        let name = "hw.model"
        var charCount = 0
        sysctlbyname(name, nil, &charCount, nil, 0)
        let ptr = UnsafeMutablePointer<CChar>.allocate(capacity: charCount)
        defer { ptr.deallocate() }
        sysctlbyname(name, ptr, /* serves as input */ &charCount, nil, 0)
        return String(cString: ptr)
    }

    private static func unameMachine() -> String {
        var systemInfo = utsname()
        uname(&systemInfo)
        let mirror = Mirror(reflecting: systemInfo.machine)

        let identifier = mirror.children.reduce("") { identifier, element in
            guard let value = element.value as? Int8, value != 0 else { return identifier }
            return identifier + String(UnicodeScalar(UInt8(value)))
        }
        return identifier
    }

    public lazy var systemModel: () -> String = {
        if Current.isMac {
            return Self.sysctlModel()
        } else {
            return Self.unameMachine()
        }
    }

    public lazy var idleTime: () -> Measurement<UnitDuration>? = {
        #if targetEnvironment(macCatalyst) || os(macOS)
        let seconds = CGEventSource.secondsSinceLastEventType(
            .combinedSessionState,
            eventType: /*
                Apple's docs say:
                > The event type to access. To get the elapsed time since the previous input event—keyboard, mouse, or
                > tablet—specify kCGAnyInputEventType.
                But kCGAnyInputEventType isn't available in Swift. In Objective-C it's defined as `((CGEventType)(~0))`
                */
            CGEventType(rawValue: ~0)!
        )
        return .init(value: seconds, unit: .seconds)
        #else
        return nil
        #endif
    }

    public var screens: () -> [DeviceScreen]? = {
        #if targetEnvironment(macCatalyst) || os(macOS)
        return Current.macBridge.screens.map { .init(identifier: $0.identifier, name: $0.name) }
        #elseif os(macOS)
        return NSScreen.screens.map { .init(identifier: $0.haIdentifier, name: $0.localizedName) }
        #else
        return nil
        #endif
    }
}
