import Foundation
import HADashboardPanelsKit

/// What the preview host answers the radio frequency panel with: a transmitter and a receiver.
@MainActor
final class DashboardRadioFrequencyPreviewServer {
    /// `radio_frequency/list`.
    var list: HADashboardValue = [
        "transmitters": [[
            "entity_id": "radio_frequency.garage_transmitter", "device_id": "rf-1", "config_entry_id": "01RF",
            "supported_frequency_ranges": [[433_920_000, 433_920_000], [868_000_000, 870_000_000]],
            "supported_modulations": ["ook", "fsk"],
        ]],
        "receivers": [[
            "entity_id": "radio_frequency.garage_receiver", "device_id": "rf-1", "config_entry_id": "01RF",
            "supported_frequency_ranges": [[433_050_000, 434_790_000]], "supported_modulations": ["ook"],
        ]],
    ]

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: RadioFrequencyServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .list: .success(list)
        }
    }
}
