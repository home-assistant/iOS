import Foundation
import HADashboardUIKit

/// What a server answers the hardware pages with, in previews, tests and the demo app: Home
/// Assistant OS on a Yellow with a Zigbee stick, and a minute of processor and memory readings.
public enum SystemPagesHardwareFixtures {
    public static let hardware: HADashboardValue = [
        "hardware": [
            [
                "board": [
                    "manufacturer": "homeassistant",
                    "model": "yellow",
                    "revision": "1.2",
                    "hassio_board_id": "yellow",
                ],
                "config_entries": ["yellow"],
                "name": "Home Assistant Yellow",
                "url": "https://yellow.home-assistant.io/documentation/",
            ],
            [
                "dongle": [
                    "manufacturer": "Nabu Casa",
                    "description": "Home Assistant Connect ZBT-2",
                    "vid": "303A",
                    "pid": "4001",
                    "serial_number": "80B54EEFAE18",
                ],
                "config_entries": ["zbt2"],
                "name": "Home Assistant Connect ZBT-2",
            ],
        ],
    ]

    public static let operatingSystem: HADashboardValue = [
        "version": "17.0",
        "version_latest": "17.0",
        "board": "yellow",
        "boot": "A",
        "data_disk": "/dev/nvme0n1",
    ]

    public static let supervisorHardware: HADashboardValue = [
        "devices": [
            [
                "name": "ttyAMA1",
                "sysfs": "/sys/devices/platform/soc/fe201800.serial/tty/ttyAMA1",
                "dev_path": "/dev/ttyAMA1",
                "subsystem": "tty",
                "by_id": .null,
                "attributes": ["DEVNAME": "/dev/ttyAMA1", "MAJOR": "204", "MINOR": "65", "SUBSYSTEM": "tty"],
                "children": [],
            ],
            [
                "name": "ttyACM0",
                "sysfs": "/sys/devices/platform/scb/fd500000.pcie/usb1/1-1/1-1.2/1-1.2:1.0/tty/ttyACM0",
                "dev_path": "/dev/ttyACM0",
                "subsystem": "tty",
                "by_id": "/dev/serial/by-id/usb-Nabu_Casa_ZBT-2_80B54EEFAE18-if00",
                "attributes": ["DEVNAME": "/dev/ttyACM0", "ID_VENDOR": "Nabu_Casa", "ID_MODEL": "ZBT-2"],
                "children": [],
            ],
            [
                "name": "nvme0n1",
                "sysfs": "/sys/devices/platform/scb/fd500000.pcie/pci0000:00/nvme/nvme0/nvme0n1",
                "dev_path": "/dev/nvme0n1",
                "subsystem": "block",
                "by_id": "/dev/disk/by-id/nvme-Samsung_SSD_980_500GB",
                "attributes": ["DEVNAME": "/dev/nvme0n1", "DEVTYPE": "disk", "ID_MODEL": "Samsung SSD 980 500GB"],
                "children": [],
            ],
        ],
    ]

    /// Twelve readings, five seconds apart, the last one the newest.
    public static var systemStatus: [HADashboardValue] {
        let cpu: [Double] = [6, 7, 5, 9, 14, 31, 22, 12, 8, 7, 6, 8]
        return cpu.enumerated().map { index, percent in
            [
                "cpu_percent": .number(percent),
                "memory_used_percent": .number(41 + Double(index) * 0.2),
                "memory_used_mb": .number(3210 + Double(index) * 16),
                "memory_free_mb": .number(4620 - Double(index) * 16),
                "timestamp": .string("2026-06-01T10:00:\(String(format: "%02d", index * 5))+00:00"),
            ]
        }
    }

    /// `GET /mounts`: a share that is up, one that failed, and a local disk.
    public static let mounts: HADashboardValue = [
        "default_backup_mount": "nas_backups",
        "mounts": [
            [
                "name": "nas_backups", "usage": "backup", "type": "cifs", "read_only": false, "state": "active",
                "server": "192.0.2.20", "share": "backups",
            ],
            [
                "name": "films", "usage": "media", "type": "nfs", "read_only": true, "state": "failed",
                "server": "nas.example.com", "path": "/volume1/films",
            ],
            [
                "name": "archive", "usage": "share", "type": "disk", "read_only": false, "state": "active",
                "uuid": "0d4b6e7a-11f2-4c9c-9a57-3a1b5c6d7e8f", "filesystem": "ext4",
            ],
        ],
    ]

    /// `GET /os/datadisk/list`
    public static let dataDisks: HADashboardValue = [
        "devices": ["/dev/sda"],
        "disks": [
            [
                "name": "Samsung Portable SSD T7", "vendor": "Samsung", "model": "PSSD T7", "serial": "S6XJNS0T",
                "size": 1_000_204_886_016, "id": "Samsung-PSSD-T7-S6XJNS0T", "dev_path": "/dev/sda",
            ],
        ],
    ]
}
