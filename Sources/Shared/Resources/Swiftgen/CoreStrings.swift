// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
public enum CoreStrings {
  /// Active
  public static var commonStateActive: String { return CoreStrings.tr("Core", "common::state::active") }
  /// Auto
  public static var commonStateAuto: String { return CoreStrings.tr("Core", "common::state::auto") }
  /// Charging
  public static var commonStateCharging: String { return CoreStrings.tr("Core", "common::state::charging") }
  /// Closed
  public static var commonStateClosed: String { return CoreStrings.tr("Core", "common::state::closed") }
  /// Closing
  public static var commonStateClosing: String { return CoreStrings.tr("Core", "common::state::closing") }
  /// Connected
  public static var commonStateConnected: String { return CoreStrings.tr("Core", "common::state::connected") }
  /// Disabled
  public static var commonStateDisabled: String { return CoreStrings.tr("Core", "common::state::disabled") }
  /// Discharging
  public static var commonStateDischarging: String { return CoreStrings.tr("Core", "common::state::discharging") }
  /// Disconnected
  public static var commonStateDisconnected: String { return CoreStrings.tr("Core", "common::state::disconnected") }
  /// Empty
  public static var commonStateEmpty: String { return CoreStrings.tr("Core", "common::state::empty") }
  /// Enabled
  public static var commonStateEnabled: String { return CoreStrings.tr("Core", "common::state::enabled") }
  /// Error
  public static var commonStateError: String { return CoreStrings.tr("Core", "common::state::error") }
  /// Fault
  public static var commonStateFault: String { return CoreStrings.tr("Core", "common::state::fault") }
  /// Full
  public static var commonStateFull: String { return CoreStrings.tr("Core", "common::state::full") }
  /// High
  public static var commonStateHigh: String { return CoreStrings.tr("Core", "common::state::high") }
  /// Home
  public static var commonStateHome: String { return CoreStrings.tr("Core", "common::state::home") }
  /// Idle
  public static var commonStateIdle: String { return CoreStrings.tr("Core", "common::state::idle") }
  /// Locked
  public static var commonStateLocked: String { return CoreStrings.tr("Core", "common::state::locked") }
  /// Low
  public static var commonStateLow: String { return CoreStrings.tr("Core", "common::state::low") }
  /// Manual
  public static var commonStateManual: String { return CoreStrings.tr("Core", "common::state::manual") }
  /// Medium
  public static var commonStateMedium: String { return CoreStrings.tr("Core", "common::state::medium") }
  /// No
  public static var commonStateNo: String { return CoreStrings.tr("Core", "common::state::no") }
  /// Normal
  public static var commonStateNormal: String { return CoreStrings.tr("Core", "common::state::normal") }
  /// Away
  public static var commonStateNotHome: String { return CoreStrings.tr("Core", "common::state::not_home") }
  /// Off
  public static var commonStateOff: String { return CoreStrings.tr("Core", "common::state::off") }
  /// On
  public static var commonStateOn: String { return CoreStrings.tr("Core", "common::state::on") }
  /// Open
  public static var commonStateOpen: String { return CoreStrings.tr("Core", "common::state::open") }
  /// Opening
  public static var commonStateOpening: String { return CoreStrings.tr("Core", "common::state::opening") }
  /// Paused
  public static var commonStatePaused: String { return CoreStrings.tr("Core", "common::state::paused") }
  /// Standby
  public static var commonStateStandby: String { return CoreStrings.tr("Core", "common::state::standby") }
  /// Stopped
  public static var commonStateStopped: String { return CoreStrings.tr("Core", "common::state::stopped") }
  /// Unlocked
  public static var commonStateUnlocked: String { return CoreStrings.tr("Core", "common::state::unlocked") }
  /// Very high
  public static var commonStateVeryHigh: String { return CoreStrings.tr("Core", "common::state::very_high") }
  /// Very low
  public static var commonStateVeryLow: String { return CoreStrings.tr("Core", "common::state::very_low") }
  /// Yes
  public static var commonStateYes: String { return CoreStrings.tr("Core", "common::state::yes") }
  /// AI task
  public static var componentAiTaskTitle: String { return CoreStrings.tr("Core", "component::ai_task::title") }
  /// Off
  public static var componentAirzoneEntitySelectSleepTimesStateOff: String { return CoreStrings.tr("Core", "component::airzone::entity::select::sleep_times::state::off") }
  /// Armed
  public static var componentAlarmControlPanelEntityComponentStateArmed: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::armed") }
  /// Armed away
  public static var componentAlarmControlPanelEntityComponentStateArmedAway: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::armed_away") }
  /// Armed custom bypass
  public static var componentAlarmControlPanelEntityComponentStateArmedCustomBypass: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::armed_custom_bypass") }
  /// Armed home
  public static var componentAlarmControlPanelEntityComponentStateArmedHome: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::armed_home") }
  /// Armed night
  public static var componentAlarmControlPanelEntityComponentStateArmedNight: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::armed_night") }
  /// Armed vacation
  public static var componentAlarmControlPanelEntityComponentStateArmedVacation: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::armed_vacation") }
  /// Arming
  public static var componentAlarmControlPanelEntityComponentStateArming: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::arming") }
  /// Disarmed
  public static var componentAlarmControlPanelEntityComponentStateDisarmed: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::disarmed") }
  /// Disarming
  public static var componentAlarmControlPanelEntityComponentStateDisarming: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::disarming") }
  /// Pending
  public static var componentAlarmControlPanelEntityComponentStatePending: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::pending") }
  /// Triggered
  public static var componentAlarmControlPanelEntityComponentStateTriggered: String { return CoreStrings.tr("Core", "component::alarm_control_panel::entity_component::_::state::triggered") }
  /// Alarm control panel
  public static var componentAlarmControlPanelTitle: String { return CoreStrings.tr("Core", "component::alarm_control_panel::title") }
  /// Idle
  public static var componentAlertEntityComponentStateIdle: String { return CoreStrings.tr("Core", "component::alert::entity_component::_::state::idle") }
  /// Acknowledged
  public static var componentAlertEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::alert::entity_component::_::state::off") }
  /// Active
  public static var componentAlertEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::alert::entity_component::_::state::on") }
  /// Alert
  public static var componentAlertTitle: String { return CoreStrings.tr("Core", "component::alert::title") }
  /// Idle
  public static var componentAssistSatelliteEntityComponentStateIdle: String { return CoreStrings.tr("Core", "component::assist_satellite::entity_component::_::state::idle") }
  /// Listening
  public static var componentAssistSatelliteEntityComponentStateListening: String { return CoreStrings.tr("Core", "component::assist_satellite::entity_component::_::state::listening") }
  /// Processing
  public static var componentAssistSatelliteEntityComponentStateProcessing: String { return CoreStrings.tr("Core", "component::assist_satellite::entity_component::_::state::processing") }
  /// Responding
  public static var componentAssistSatelliteEntityComponentStateResponding: String { return CoreStrings.tr("Core", "component::assist_satellite::entity_component::_::state::responding") }
  /// Assist satellite
  public static var componentAssistSatelliteTitle: String { return CoreStrings.tr("Core", "component::assist_satellite::title") }
  /// Off
  public static var componentAutomationEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::automation::entity_component::_::state::off") }
  /// On
  public static var componentAutomationEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::automation::entity_component::_::state::on") }
  /// Automation
  public static var componentAutomationTitle: String { return CoreStrings.tr("Core", "component::automation::title") }
  /// Off
  public static var componentBinarySensorEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::_::state::off") }
  /// On
  public static var componentBinarySensorEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::_::state::on") }
  /// Disconnected
  public static var componentBinarySensorEntityComponentConnectivityStateOff: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::connectivity::state::off") }
  /// Connected
  public static var componentBinarySensorEntityComponentConnectivityStateOn: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::connectivity::state::on") }
  /// Closed
  public static var componentBinarySensorEntityComponentDoorStateOff: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::door::state::off") }
  /// Open
  public static var componentBinarySensorEntityComponentDoorStateOn: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::door::state::on") }
  /// Closed
  public static var componentBinarySensorEntityComponentGarageDoorStateOff: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::garage_door::state::off") }
  /// Open
  public static var componentBinarySensorEntityComponentGarageDoorStateOn: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::garage_door::state::on") }
  /// Locked
  public static var componentBinarySensorEntityComponentLockStateOff: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::lock::state::off") }
  /// Unlocked
  public static var componentBinarySensorEntityComponentLockStateOn: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::lock::state::on") }
  /// Closed
  public static var componentBinarySensorEntityComponentOpeningStateOff: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::opening::state::off") }
  /// Open
  public static var componentBinarySensorEntityComponentOpeningStateOn: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::opening::state::on") }
  /// Away
  public static var componentBinarySensorEntityComponentPresenceStateOff: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::presence::state::off") }
  /// Home
  public static var componentBinarySensorEntityComponentPresenceStateOn: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::presence::state::on") }
  /// Closed
  public static var componentBinarySensorEntityComponentWindowStateOff: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::window::state::off") }
  /// Open
  public static var componentBinarySensorEntityComponentWindowStateOn: String { return CoreStrings.tr("Core", "component::binary_sensor::entity_component::window::state::on") }
  /// Binary sensor
  public static var componentBinarySensorTitle: String { return CoreStrings.tr("Core", "component::binary_sensor::title") }
  /// Button
  public static var componentButtonTitle: String { return CoreStrings.tr("Core", "component::button::title") }
  /// Off
  public static var componentCalendarEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::calendar::entity_component::_::state::off") }
  /// On
  public static var componentCalendarEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::calendar::entity_component::_::state::on") }
  /// No
  public static var componentCalendarEntityComponentStateAttributesAllDayStateFalse: String { return CoreStrings.tr("Core", "component::calendar::entity_component::_::state_attributes::all_day::state::false") }
  /// Yes
  public static var componentCalendarEntityComponentStateAttributesAllDayStateTrue: String { return CoreStrings.tr("Core", "component::calendar::entity_component::_::state_attributes::all_day::state::true") }
  /// Calendar
  public static var componentCalendarTitle: String { return CoreStrings.tr("Core", "component::calendar::title") }
  /// Idle
  public static var componentCameraEntityComponentStateIdle: String { return CoreStrings.tr("Core", "component::camera::entity_component::_::state::idle") }
  /// Recording
  public static var componentCameraEntityComponentStateRecording: String { return CoreStrings.tr("Core", "component::camera::entity_component::_::state::recording") }
  /// Streaming
  public static var componentCameraEntityComponentStateStreaming: String { return CoreStrings.tr("Core", "component::camera::entity_component::_::state::streaming") }
  /// Disabled
  public static var componentCameraEntityComponentStateAttributesMotionDetectionStateFalse: String { return CoreStrings.tr("Core", "component::camera::entity_component::_::state_attributes::motion_detection::state::false") }
  /// Enabled
  public static var componentCameraEntityComponentStateAttributesMotionDetectionStateTrue: String { return CoreStrings.tr("Core", "component::camera::entity_component::_::state_attributes::motion_detection::state::true") }
  /// Camera
  public static var componentCameraTitle: String { return CoreStrings.tr("Core", "component::camera::title") }
  /// Auto
  public static var componentClimateEntityComponentStateAuto: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state::auto") }
  /// Cool
  public static var componentClimateEntityComponentStateCool: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state::cool") }
  /// Dry
  public static var componentClimateEntityComponentStateDry: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state::dry") }
  /// Fan only
  public static var componentClimateEntityComponentStateFanOnly: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state::fan_only") }
  /// Heat
  public static var componentClimateEntityComponentStateHeat: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state::heat") }
  /// Heat/Cool
  public static var componentClimateEntityComponentStateHeatCool: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state::heat_cool") }
  /// Off
  public static var componentClimateEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state::off") }
  /// Off
  public static var componentClimateEntityComponentStateAttributesFanModeStateOff: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state_attributes::fan_mode::state::off") }
  /// On
  public static var componentClimateEntityComponentStateAttributesFanModeStateOn: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state_attributes::fan_mode::state::on") }
  /// Idle
  public static var componentClimateEntityComponentStateAttributesHvacActionStateIdle: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state_attributes::hvac_action::state::idle") }
  /// Off
  public static var componentClimateEntityComponentStateAttributesHvacActionStateOff: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state_attributes::hvac_action::state::off") }
  /// Home
  public static var componentClimateEntityComponentStateAttributesPresetModeStateHome: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state_attributes::preset_mode::state::home") }
  /// Off
  public static var componentClimateEntityComponentStateAttributesSwingModeStateOff: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state_attributes::swing_mode::state::off") }
  /// On
  public static var componentClimateEntityComponentStateAttributesSwingModeStateOn: String { return CoreStrings.tr("Core", "component::climate::entity_component::_::state_attributes::swing_mode::state::on") }
  /// Climate
  public static var componentClimateTitle: String { return CoreStrings.tr("Core", "component::climate::title") }
  /// Configure
  public static var componentConfiguratorEntityComponentStateConfigure: String { return CoreStrings.tr("Core", "component::configurator::entity_component::_::state::configure") }
  /// Configured
  public static var componentConfiguratorEntityComponentStateConfigured: String { return CoreStrings.tr("Core", "component::configurator::entity_component::_::state::configured") }
  /// Configurator
  public static var componentConfiguratorTitle: String { return CoreStrings.tr("Core", "component::configurator::title") }
  /// Counter
  public static var componentCounterEntityComponentName: String { return CoreStrings.tr("Core", "component::counter::entity_component::_::name") }
  /// No
  public static var componentCounterEntityComponentStateAttributesEditableStateFalse: String { return CoreStrings.tr("Core", "component::counter::entity_component::_::state_attributes::editable::state::false") }
  /// Yes
  public static var componentCounterEntityComponentStateAttributesEditableStateTrue: String { return CoreStrings.tr("Core", "component::counter::entity_component::_::state_attributes::editable::state::true") }
  /// Closed
  public static var componentCoverEntityComponentStateClosed: String { return CoreStrings.tr("Core", "component::cover::entity_component::_::state::closed") }
  /// Closing
  public static var componentCoverEntityComponentStateClosing: String { return CoreStrings.tr("Core", "component::cover::entity_component::_::state::closing") }
  /// Open
  public static var componentCoverEntityComponentStateOpen: String { return CoreStrings.tr("Core", "component::cover::entity_component::_::state::open") }
  /// Opening
  public static var componentCoverEntityComponentStateOpening: String { return CoreStrings.tr("Core", "component::cover::entity_component::_::state::opening") }
  /// Stopped
  public static var componentCoverEntityComponentStateStopped: String { return CoreStrings.tr("Core", "component::cover::entity_component::_::state::stopped") }
  /// Cover
  public static var componentCoverTitle: String { return CoreStrings.tr("Core", "component::cover::title") }
  /// Date
  public static var componentDateTitle: String { return CoreStrings.tr("Core", "component::date::title") }
  /// Date/Time
  public static var componentDatetimeTitle: String { return CoreStrings.tr("Core", "component::datetime::title") }
  /// Idle
  public static var componentDelugeEntitySensorStatusStateIdle: String { return CoreStrings.tr("Core", "component::deluge::entity::sensor::status::state::idle") }
  /// Off
  public static var componentDemoEntityClimateUbercoolStateAttributesSwingModeStateOff: String { return CoreStrings.tr("Core", "component::demo::entity::climate::ubercool::state_attributes::swing_mode::state::off") }
  /// Away
  public static var componentDemoEntitySensorThermostatModeStateAway: String { return CoreStrings.tr("Core", "component::demo::entity::sensor::thermostat_mode::state::away") }
  /// Home
  public static var componentDeviceTrackerEntityComponentStateHome: String { return CoreStrings.tr("Core", "component::device_tracker::entity_component::_::state::home") }
  /// Away
  public static var componentDeviceTrackerEntityComponentStateNotHome: String { return CoreStrings.tr("Core", "component::device_tracker::entity_component::_::state::not_home") }
  /// Device tracker
  public static var componentDeviceTrackerTitle: String { return CoreStrings.tr("Core", "component::device_tracker::title") }
  /// Off
  public static var componentEcoforestEntitySensorStatusStateOff: String { return CoreStrings.tr("Core", "component::ecoforest::entity::sensor::status::state::off") }
  /// On
  public static var componentEcoforestEntitySensorStatusStateOn: String { return CoreStrings.tr("Core", "component::ecoforest::entity::sensor::status::state::on") }
  /// Standby
  public static var componentEcoforestEntitySensorStatusStateStandBy: String { return CoreStrings.tr("Core", "component::ecoforest::entity::sensor::status::state::stand_by") }
  /// Event
  public static var componentEventTitle: String { return CoreStrings.tr("Core", "component::event::title") }
  /// Off
  public static var componentFanEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::fan::entity_component::_::state::off") }
  /// On
  public static var componentFanEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::fan::entity_component::_::state::on") }
  /// No
  public static var componentFanEntityComponentStateAttributesOscillatingStateFalse: String { return CoreStrings.tr("Core", "component::fan::entity_component::_::state_attributes::oscillating::state::false") }
  /// Yes
  public static var componentFanEntityComponentStateAttributesOscillatingStateTrue: String { return CoreStrings.tr("Core", "component::fan::entity_component::_::state_attributes::oscillating::state::true") }
  /// Fan
  public static var componentFanTitle: String { return CoreStrings.tr("Core", "component::fan::title") }
  /// Idle
  public static var componentFritzboxCallmonitorEntitySensorFritzboxCallmonitorStateIdle: String { return CoreStrings.tr("Core", "component::fritzbox_callmonitor::entity::sensor::fritzbox_callmonitor::state::idle") }
  /// Open
  public static var componentGardenaBluetoothEntitySwitchStateName: String { return CoreStrings.tr("Core", "component::gardena_bluetooth::entity::switch::state::name") }
  /// Geolocation
  public static var componentGeoLocationTitle: String { return CoreStrings.tr("Core", "component::geo_location::title") }
  /// Enabled
  public static var componentGoogleMailServicesSetVacationFieldsEnabledName: String { return CoreStrings.tr("Core", "component::google_mail::services::set_vacation::fields::enabled::name") }
  /// Closed
  public static var componentGroupEntityComponentStateClosed: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::closed") }
  /// Home
  public static var componentGroupEntityComponentStateHome: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::home") }
  /// Locked
  public static var componentGroupEntityComponentStateLocked: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::locked") }
  /// Away
  public static var componentGroupEntityComponentStateNotHome: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::not_home") }
  /// Off
  public static var componentGroupEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::off") }
  /// OK
  public static var componentGroupEntityComponentStateOk: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::ok") }
  /// On
  public static var componentGroupEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::on") }
  /// Open
  public static var componentGroupEntityComponentStateOpen: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::open") }
  /// Problem
  public static var componentGroupEntityComponentStateProblem: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::problem") }
  /// Unlocked
  public static var componentGroupEntityComponentStateUnlocked: String { return CoreStrings.tr("Core", "component::group::entity_component::_::state::unlocked") }
  /// Group
  public static var componentGroupTitle: String { return CoreStrings.tr("Core", "component::group::title") }
  /// Standby
  public static var componentHdmiCecServicesStandbyName: String { return CoreStrings.tr("Core", "component::hdmi_cec::services::standby::name") }
  /// Away
  public static var componentHomekitControllerEntitySelectEcobeeModeStateAway: String { return CoreStrings.tr("Core", "component::homekit_controller::entity::select::ecobee_mode::state::away") }
  /// Home
  public static var componentHomekitControllerEntitySelectEcobeeModeStateHome: String { return CoreStrings.tr("Core", "component::homekit_controller::entity::select::ecobee_mode::state::home") }
  /// Disabled
  public static var componentHomekitControllerEntitySensorThreadStatusStateDisabled: String { return CoreStrings.tr("Core", "component::homekit_controller::entity::sensor::thread_status::state::disabled") }
  /// Connected
  public static var componentHueEntitySensorZigbeeConnectivityStateConnected: String { return CoreStrings.tr("Core", "component::hue::entity::sensor::zigbee_connectivity::state::connected") }
  /// Disconnected
  public static var componentHueEntitySensorZigbeeConnectivityStateDisconnected: String { return CoreStrings.tr("Core", "component::hue::entity::sensor::zigbee_connectivity::state::disconnected") }
  /// Off
  public static var componentHumidifierEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::humidifier::entity_component::_::state::off") }
  /// On
  public static var componentHumidifierEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::humidifier::entity_component::_::state::on") }
  /// Idle
  public static var componentHumidifierEntityComponentStateAttributesActionStateIdle: String { return CoreStrings.tr("Core", "component::humidifier::entity_component::_::state_attributes::action::state::idle") }
  /// Off
  public static var componentHumidifierEntityComponentStateAttributesActionStateOff: String { return CoreStrings.tr("Core", "component::humidifier::entity_component::_::state_attributes::action::state::off") }
  /// Home
  public static var componentHumidifierEntityComponentStateAttributesModeStateHome: String { return CoreStrings.tr("Core", "component::humidifier::entity_component::_::state_attributes::mode::state::home") }
  /// Humidifier
  public static var componentHumidifierTitle: String { return CoreStrings.tr("Core", "component::humidifier::title") }
  /// Image
  public static var componentImageTitle: String { return CoreStrings.tr("Core", "component::image::title") }
  /// Image processing
  public static var componentImageProcessingTitle: String { return CoreStrings.tr("Core", "component::image_processing::title") }
  /// Device is already configured
  public static var componentImprovBleConfigAbortAlreadyConfigured: String { return CoreStrings.tr("Core", "component::improv_ble::config::abort::already_configured") }
  /// Failed to connect
  public static var componentImprovBleConfigAbortCannotConnect: String { return CoreStrings.tr("Core", "component::improv_ble::config::abort::cannot_connect") }
  /// The device is either already connected to Wi-Fi, or no longer able to connect to Wi-Fi. If you want to connect it to another network, try factory resetting it first.
  public static var componentImprovBleConfigAbortCharacteristicMissing: String { return CoreStrings.tr("Core", "component::improv_ble::config::abort::characteristic_missing") }
  /// No devices found on the network
  public static var componentImprovBleConfigAbortNoDevicesFound: String { return CoreStrings.tr("Core", "component::improv_ble::config::abort::no_devices_found") }
  /// The device has successfully connected to the Wi-Fi network.
  public static var componentImprovBleConfigAbortProvisionSuccessful: String { return CoreStrings.tr("Core", "component::improv_ble::config::abort::provision_successful") }
  /// The device has successfully connected to the Wi-Fi network.
  /// 
  /// Please finish the setup by following the [setup instructions]({url}).
  public static var componentImprovBleConfigAbortProvisionSuccessfulUrl: String { return CoreStrings.tr("Core", "component::improv_ble::config::abort::provision_successful_url") }
  /// Unexpected error
  public static var componentImprovBleConfigAbortUnknown: String { return CoreStrings.tr("Core", "component::improv_ble::config::abort::unknown") }
  /// The device could not connect to the Wi-Fi network. Check that the SSID and password are correct and try again.
  public static var componentImprovBleConfigErrorUnableToConnect: String { return CoreStrings.tr("Core", "component::improv_ble::config::error::unable_to_connect") }
  /// {name}
  public static var componentImprovBleConfigFlowTitle: String { return CoreStrings.tr("Core", "component::improv_ble::config::flow_title") }
  /// The device requires authorization, please press its authorization button or consult the device's manual for how to proceed.
  public static var componentImprovBleConfigProgressAuthorize: String { return CoreStrings.tr("Core", "component::improv_ble::config::progress::authorize") }
  /// The device is connecting to the Wi-Fi network.
  public static var componentImprovBleConfigProgressProvisioning: String { return CoreStrings.tr("Core", "component::improv_ble::config::progress::provisioning") }
  /// Do you want to set up {name}?
  public static var componentImprovBleConfigStepBluetoothConfirmDescription: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::bluetooth_confirm::description") }
  /// The device is now identifying itself, for example by blinking or beeping.
  public static var componentImprovBleConfigStepIdentifyDescription: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::identify::description") }
  /// Choose next step.
  public static var componentImprovBleConfigStepMainMenuDescription: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::main_menu::description") }
  /// Identify device
  public static var componentImprovBleConfigStepMainMenuMenuOptionsIdentify: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::main_menu::menu_options::identify") }
  /// Connect device to a Wi-Fi network
  public static var componentImprovBleConfigStepMainMenuMenuOptionsProvision: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::main_menu::menu_options::provision") }
  /// Password
  public static var componentImprovBleConfigStepProvisionDataPassword: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::provision::data::password") }
  /// SSID
  public static var componentImprovBleConfigStepProvisionDataSsid: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::provision::data::ssid") }
  /// Enter Wi-Fi credentials to connect the device to your network.
  public static var componentImprovBleConfigStepProvisionDescription: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::provision::description") }
  /// Device
  public static var componentImprovBleConfigStepUserDataAddress: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::user::data::address") }
  /// Choose a device to set up
  public static var componentImprovBleConfigStepUserDescription: String { return CoreStrings.tr("Core", "component::improv_ble::config::step::user::description") }
  /// Off
  public static var componentInputBooleanEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::input_boolean::entity_component::_::state::off") }
  /// On
  public static var componentInputBooleanEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::input_boolean::entity_component::_::state::on") }
  /// No
  public static var componentInputBooleanEntityComponentStateAttributesEditableStateFalse: String { return CoreStrings.tr("Core", "component::input_boolean::entity_component::_::state_attributes::editable::state::false") }
  /// Yes
  public static var componentInputBooleanEntityComponentStateAttributesEditableStateTrue: String { return CoreStrings.tr("Core", "component::input_boolean::entity_component::_::state_attributes::editable::state::true") }
  /// Input boolean
  public static var componentInputBooleanTitle: String { return CoreStrings.tr("Core", "component::input_boolean::title") }
  /// No
  public static var componentInputButtonEntityComponentStateAttributesEditableStateFalse: String { return CoreStrings.tr("Core", "component::input_button::entity_component::_::state_attributes::editable::state::false") }
  /// Yes
  public static var componentInputButtonEntityComponentStateAttributesEditableStateTrue: String { return CoreStrings.tr("Core", "component::input_button::entity_component::_::state_attributes::editable::state::true") }
  /// Input button
  public static var componentInputButtonTitle: String { return CoreStrings.tr("Core", "component::input_button::title") }
  /// No
  public static var componentInputDatetimeEntityComponentStateAttributesEditableStateFalse: String { return CoreStrings.tr("Core", "component::input_datetime::entity_component::_::state_attributes::editable::state::false") }
  /// Yes
  public static var componentInputDatetimeEntityComponentStateAttributesEditableStateTrue: String { return CoreStrings.tr("Core", "component::input_datetime::entity_component::_::state_attributes::editable::state::true") }
  /// Input datetime
  public static var componentInputDatetimeTitle: String { return CoreStrings.tr("Core", "component::input_datetime::title") }
  /// No
  public static var componentInputNumberEntityComponentStateAttributesEditableStateFalse: String { return CoreStrings.tr("Core", "component::input_number::entity_component::_::state_attributes::editable::state::false") }
  /// Yes
  public static var componentInputNumberEntityComponentStateAttributesEditableStateTrue: String { return CoreStrings.tr("Core", "component::input_number::entity_component::_::state_attributes::editable::state::true") }
  /// Input number
  public static var componentInputNumberTitle: String { return CoreStrings.tr("Core", "component::input_number::title") }
  /// No
  public static var componentInputSelectEntityComponentStateAttributesEditableStateFalse: String { return CoreStrings.tr("Core", "component::input_select::entity_component::_::state_attributes::editable::state::false") }
  /// Yes
  public static var componentInputSelectEntityComponentStateAttributesEditableStateTrue: String { return CoreStrings.tr("Core", "component::input_select::entity_component::_::state_attributes::editable::state::true") }
  /// Input select
  public static var componentInputSelectTitle: String { return CoreStrings.tr("Core", "component::input_select::title") }
  /// No
  public static var componentInputTextEntityComponentStateAttributesEditableStateFalse: String { return CoreStrings.tr("Core", "component::input_text::entity_component::_::state_attributes::editable::state::false") }
  /// Yes
  public static var componentInputTextEntityComponentStateAttributesEditableStateTrue: String { return CoreStrings.tr("Core", "component::input_text::entity_component::_::state_attributes::editable::state::true") }
  /// Input text
  public static var componentInputTextTitle: String { return CoreStrings.tr("Core", "component::input_text::title") }
  /// Idle
  public static var componentIppEntitySensorPrinterStateIdle: String { return CoreStrings.tr("Core", "component::ipp::entity::sensor::printer::state::idle") }
  /// Docked
  public static var componentLawnMowerEntityComponentStateDocked: String { return CoreStrings.tr("Core", "component::lawn_mower::entity_component::_::state::docked") }
  /// Error
  public static var componentLawnMowerEntityComponentStateError: String { return CoreStrings.tr("Core", "component::lawn_mower::entity_component::_::state::error") }
  /// Idle
  public static var componentLawnMowerEntityComponentStateIdle: String { return CoreStrings.tr("Core", "component::lawn_mower::entity_component::_::state::idle") }
  /// Mowing
  public static var componentLawnMowerEntityComponentStateMowing: String { return CoreStrings.tr("Core", "component::lawn_mower::entity_component::_::state::mowing") }
  /// Paused
  public static var componentLawnMowerEntityComponentStatePaused: String { return CoreStrings.tr("Core", "component::lawn_mower::entity_component::_::state::paused") }
  /// Returning
  public static var componentLawnMowerEntityComponentStateReturning: String { return CoreStrings.tr("Core", "component::lawn_mower::entity_component::_::state::returning") }
  /// Lawn mower
  public static var componentLawnMowerTitle: String { return CoreStrings.tr("Core", "component::lawn_mower::title") }
  /// Off
  public static var componentLightEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::light::entity_component::_::state::off") }
  /// On
  public static var componentLightEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::light::entity_component::_::state::on") }
  /// Light
  public static var componentLightTitle: String { return CoreStrings.tr("Core", "component::light::title") }
  /// Off
  public static var componentLitterrobotEntitySensorStatusCodeStateOff: String { return CoreStrings.tr("Core", "component::litterrobot::entity::sensor::status_code::state::off") }
  /// Paused
  public static var componentLitterrobotEntitySensorStatusCodeStateP: String { return CoreStrings.tr("Core", "component::litterrobot::entity::sensor::status_code::state::p") }
  /// Off
  public static var componentLitterrobotPlatformSensorStateLitterrobotStatusCodeOff: String { return CoreStrings.tr("Core", "component::litterrobot::platform::sensor::state::litterrobot__status_code::off") }
  /// Paused
  public static var componentLitterrobotPlatformSensorStateLitterrobotStatusCodeP: String { return CoreStrings.tr("Core", "component::litterrobot::platform::sensor::state::litterrobot__status_code::p") }
  /// Enabled
  public static var componentLitterrobotServicesSetSleepModeFieldsEnabledName: String { return CoreStrings.tr("Core", "component::litterrobot::services::set_sleep_mode::fields::enabled::name") }
  /// Jammed
  public static var componentLockEntityComponentStateJammed: String { return CoreStrings.tr("Core", "component::lock::entity_component::_::state::jammed") }
  /// Locked
  public static var componentLockEntityComponentStateLocked: String { return CoreStrings.tr("Core", "component::lock::entity_component::_::state::locked") }
  /// Locking
  public static var componentLockEntityComponentStateLocking: String { return CoreStrings.tr("Core", "component::lock::entity_component::_::state::locking") }
  /// Open
  public static var componentLockEntityComponentStateOpen: String { return CoreStrings.tr("Core", "component::lock::entity_component::_::state::open") }
  /// Opening
  public static var componentLockEntityComponentStateOpening: String { return CoreStrings.tr("Core", "component::lock::entity_component::_::state::opening") }
  /// Unlocked
  public static var componentLockEntityComponentStateUnlocked: String { return CoreStrings.tr("Core", "component::lock::entity_component::_::state::unlocked") }
  /// Unlocking
  public static var componentLockEntityComponentStateUnlocking: String { return CoreStrings.tr("Core", "component::lock::entity_component::_::state::unlocking") }
  /// Lock
  public static var componentLockTitle: String { return CoreStrings.tr("Core", "component::lock::title") }
  /// Off
  public static var componentLutronCasetaDeviceAutomationTriggerSubtypeOff: String { return CoreStrings.tr("Core", "component::lutron_caseta::device_automation::trigger_subtype::off") }
  /// On
  public static var componentLutronCasetaDeviceAutomationTriggerSubtypeOn: String { return CoreStrings.tr("Core", "component::lutron_caseta::device_automation::trigger_subtype::on") }
  /// Buffering
  public static var componentMediaPlayerEntityComponentStateBuffering: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state::buffering") }
  /// Idle
  public static var componentMediaPlayerEntityComponentStateIdle: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state::idle") }
  /// Off
  public static var componentMediaPlayerEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state::off") }
  /// On
  public static var componentMediaPlayerEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state::on") }
  /// Paused
  public static var componentMediaPlayerEntityComponentStatePaused: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state::paused") }
  /// Playing
  public static var componentMediaPlayerEntityComponentStatePlaying: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state::playing") }
  /// Standby
  public static var componentMediaPlayerEntityComponentStateStandby: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state::standby") }
  /// No
  public static var componentMediaPlayerEntityComponentStateAttributesIsVolumeMutedStateFalse: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state_attributes::is_volume_muted::state::false") }
  /// Yes
  public static var componentMediaPlayerEntityComponentStateAttributesIsVolumeMutedStateTrue: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state_attributes::is_volume_muted::state::true") }
  /// Off
  public static var componentMediaPlayerEntityComponentStateAttributesRepeatStateOff: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state_attributes::repeat::state::off") }
  /// Off
  public static var componentMediaPlayerEntityComponentStateAttributesShuffleStateFalse: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state_attributes::shuffle::state::false") }
  /// On
  public static var componentMediaPlayerEntityComponentStateAttributesShuffleStateTrue: String { return CoreStrings.tr("Core", "component::media_player::entity_component::_::state_attributes::shuffle::state::true") }
  /// Media player
  public static var componentMediaPlayerTitle: String { return CoreStrings.tr("Core", "component::media_player::title") }
  /// Off
  public static var componentMqttSelectorSetCaCertOptionsOff: String { return CoreStrings.tr("Core", "component::mqtt::selector::set_ca_cert::options::off") }
  /// Away
  public static var componentNetatmoDeviceAutomationTriggerSubtypeAway: String { return CoreStrings.tr("Core", "component::netatmo::device_automation::trigger_subtype::away") }
  /// Notifications
  public static var componentNotifyTitle: String { return CoreStrings.tr("Core", "component::notify::title") }
  /// Number
  public static var componentNumberTitle: String { return CoreStrings.tr("Core", "component::number::title") }
  /// Away
  public static var componentOverkizEntityClimateOverkizStateAttributesFanModeStateAway: String { return CoreStrings.tr("Core", "component::overkiz::entity::climate::overkiz::state_attributes::fan_mode::state::away") }
  /// Closed
  public static var componentOverkizEntitySelectOpenClosedPartialStateClosed: String { return CoreStrings.tr("Core", "component::overkiz::entity::select::open_closed_partial::state::closed") }
  /// Open
  public static var componentOverkizEntitySelectOpenClosedPartialStateOpen: String { return CoreStrings.tr("Core", "component::overkiz::entity::select::open_closed_partial::state::open") }
  /// Closed
  public static var componentOverkizEntitySelectOpenClosedPedestrianStateClosed: String { return CoreStrings.tr("Core", "component::overkiz::entity::select::open_closed_pedestrian::state::closed") }
  /// Open
  public static var componentOverkizEntitySelectOpenClosedPedestrianStateOpen: String { return CoreStrings.tr("Core", "component::overkiz::entity::select::open_closed_pedestrian::state::open") }
  /// Closed
  public static var componentOverkizEntitySensorThreeWayHandleDirectionStateClosed: String { return CoreStrings.tr("Core", "component::overkiz::entity::sensor::three_way_handle_direction::state::closed") }
  /// Open
  public static var componentOverkizEntitySensorThreeWayHandleDirectionStateOpen: String { return CoreStrings.tr("Core", "component::overkiz::entity::sensor::three_way_handle_direction::state::open") }
  /// Home
  public static var componentPersonEntityComponentStateHome: String { return CoreStrings.tr("Core", "component::person::entity_component::_::state::home") }
  /// Away
  public static var componentPersonEntityComponentStateNotHome: String { return CoreStrings.tr("Core", "component::person::entity_component::_::state::not_home") }
  /// Person
  public static var componentPersonTitle: String { return CoreStrings.tr("Core", "component::person::title") }
  /// OK
  public static var componentPlantEntityComponentStateOk: String { return CoreStrings.tr("Core", "component::plant::entity_component::_::state::ok") }
  /// Problem
  public static var componentPlantEntityComponentStateProblem: String { return CoreStrings.tr("Core", "component::plant::entity_component::_::state::problem") }
  /// Plant Monitor
  public static var componentPlantTitle: String { return CoreStrings.tr("Core", "component::plant::title") }
  /// Home
  public static var componentPlugwiseEntityClimatePlugwiseStateAttributesPresetModeStateHome: String { return CoreStrings.tr("Core", "component::plugwise::entity::climate::plugwise::state_attributes::preset_mode::state::home") }
  /// Off
  public static var componentPlugwiseEntitySelectDhwModeStateOff: String { return CoreStrings.tr("Core", "component::plugwise::entity::select::dhw_mode::state::off") }
  /// Off
  public static var componentPlugwiseEntitySelectRegulationModeStateOff: String { return CoreStrings.tr("Core", "component::plugwise::entity::select::regulation_mode::state::off") }
  /// Idle
  public static var componentPrusalinkEntitySensorPrinterStateStateIdle: String { return CoreStrings.tr("Core", "component::prusalink::entity::sensor::printer_state::state::idle") }
  /// Paused
  public static var componentPrusalinkEntitySensorPrinterStateStatePaused: String { return CoreStrings.tr("Core", "component::prusalink::entity::sensor::printer_state::state::paused") }
  /// Off
  public static var componentRemoteEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::remote::entity_component::_::state::off") }
  /// On
  public static var componentRemoteEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::remote::entity_component::_::state::on") }
  /// Remote
  public static var componentRemoteTitle: String { return CoreStrings.tr("Core", "component::remote::title") }
  /// Off
  public static var componentRensonEntitySensorBreezeLevelStateOff: String { return CoreStrings.tr("Core", "component::renson::entity::sensor::breeze_level::state::off") }
  /// Off
  public static var componentRensonEntitySensorManualLevelStateOff: String { return CoreStrings.tr("Core", "component::renson::entity::sensor::manual_level::state::off") }
  /// Off
  public static var componentRensonEntitySensorVentilationLevelStateOff: String { return CoreStrings.tr("Core", "component::renson::entity::sensor::ventilation_level::state::off") }
  /// Off
  public static var componentRensonSelectorLevelSettingOptionsOff: String { return CoreStrings.tr("Core", "component::renson::selector::level_setting::options::off") }
  /// Off
  public static var componentReolinkEntitySelectAutoQuickReplyMessageStateOff: String { return CoreStrings.tr("Core", "component::reolink::entity::select::auto_quick_reply_message::state::off") }
  /// Off
  public static var componentReolinkEntitySelectFloodlightModeStateOff: String { return CoreStrings.tr("Core", "component::reolink::entity::select::floodlight_mode::state::off") }
  /// Off
  public static var componentRoborockEntitySelectMopIntensityStateOff: String { return CoreStrings.tr("Core", "component::roborock::entity::select::mop_intensity::state::off") }
  /// Idle
  public static var componentRoborockEntitySensorStatusStateIdle: String { return CoreStrings.tr("Core", "component::roborock::entity::sensor::status::state::idle") }
  /// Paused
  public static var componentRoborockEntitySensorStatusStatePaused: String { return CoreStrings.tr("Core", "component::roborock::entity::sensor::status::state::paused") }
  /// Off
  public static var componentRoborockEntityVacuumRoborockStateAttributesFanSpeedStateOff: String { return CoreStrings.tr("Core", "component::roborock::entity::vacuum::roborock::state_attributes::fan_speed::state::off") }
  /// Scene
  public static var componentSceneTitle: String { return CoreStrings.tr("Core", "component::scene::title") }
  /// Off
  public static var componentScheduleEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::schedule::entity_component::_::state::off") }
  /// On
  public static var componentScheduleEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::schedule::entity_component::_::state::on") }
  /// No
  public static var componentScheduleEntityComponentStateAttributesEditableStateFalse: String { return CoreStrings.tr("Core", "component::schedule::entity_component::_::state_attributes::editable::state::false") }
  /// Yes
  public static var componentScheduleEntityComponentStateAttributesEditableStateTrue: String { return CoreStrings.tr("Core", "component::schedule::entity_component::_::state_attributes::editable::state::true") }
  /// Schedule
  public static var componentScheduleTitle: String { return CoreStrings.tr("Core", "component::schedule::title") }
  /// Off
  public static var componentScriptEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::script::entity_component::_::state::off") }
  /// On
  public static var componentScriptEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::script::entity_component::_::state::on") }
  /// Script
  public static var componentScriptTitle: String { return CoreStrings.tr("Core", "component::script::title") }
  /// Select
  public static var componentSelectTitle: String { return CoreStrings.tr("Core", "component::select::title") }
  /// Off
  public static var componentSensiboEntityClimateClimateDeviceStateAttributesSwingModeStateStopped: String { return CoreStrings.tr("Core", "component::sensibo::entity::climate::climate_device::state_attributes::swing_mode::state::stopped") }
  /// Off
  public static var componentSensiboEntitySelectHorizontalswingStateStopped: String { return CoreStrings.tr("Core", "component::sensibo::entity::select::horizontalswing::state::stopped") }
  /// Off
  public static var componentSensiboEntitySelectLightStateOff: String { return CoreStrings.tr("Core", "component::sensibo::entity::select::light::state::off") }
  /// On
  public static var componentSensiboEntitySelectLightStateOn: String { return CoreStrings.tr("Core", "component::sensibo::entity::select::light::state::on") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactHighStateAttributesHorizontalswingStateStopped: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_high::state_attributes::horizontalswing::state::stopped") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactHighStateAttributesLightStateOff: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_high::state_attributes::light::state::off") }
  /// On
  public static var componentSensiboEntitySensorClimateReactHighStateAttributesLightStateOn: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_high::state_attributes::light::state::on") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactHighStateAttributesModeStateOff: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_high::state_attributes::mode::state::off") }
  /// On
  public static var componentSensiboEntitySensorClimateReactHighStateAttributesOnName: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_high::state_attributes::on::name") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactHighStateAttributesOnStateFalse: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_high::state_attributes::on::state::false") }
  /// On
  public static var componentSensiboEntitySensorClimateReactHighStateAttributesOnStateTrue: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_high::state_attributes::on::state::true") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactHighStateAttributesSwingStateStopped: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_high::state_attributes::swing::state::stopped") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactLowStateAttributesHorizontalswingStateStopped: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_low::state_attributes::horizontalswing::state::stopped") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactLowStateAttributesLightStateOff: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_low::state_attributes::light::state::off") }
  /// On
  public static var componentSensiboEntitySensorClimateReactLowStateAttributesLightStateOn: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_low::state_attributes::light::state::on") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactLowStateAttributesModeStateOff: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_low::state_attributes::mode::state::off") }
  /// On
  public static var componentSensiboEntitySensorClimateReactLowStateAttributesOnName: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_low::state_attributes::on::name") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactLowStateAttributesOnStateFalse: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_low::state_attributes::on::state::false") }
  /// On
  public static var componentSensiboEntitySensorClimateReactLowStateAttributesOnStateTrue: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_low::state_attributes::on::state::true") }
  /// Off
  public static var componentSensiboEntitySensorClimateReactLowStateAttributesSwingStateStopped: String { return CoreStrings.tr("Core", "component::sensibo::entity::sensor::climate_react_low::state_attributes::swing::state::stopped") }
  /// Off
  public static var componentSensiboEntitySwitchTimerOnSwitchStateAttributesTurnOnStateFalse: String { return CoreStrings.tr("Core", "component::sensibo::entity::switch::timer_on_switch::state_attributes::turn_on::state::false") }
  /// On
  public static var componentSensiboEntitySwitchTimerOnSwitchStateAttributesTurnOnStateTrue: String { return CoreStrings.tr("Core", "component::sensibo::entity::switch::timer_on_switch::state_attributes::turn_on::state::true") }
  /// Off
  public static var componentSensorEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::sensor::entity_component::_::state::off") }
  /// On
  public static var componentSensorEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::sensor::entity_component::_::state::on") }
  /// Sensor
  public static var componentSensorTitle: String { return CoreStrings.tr("Core", "component::sensor::title") }
  /// Idle
  public static var componentSfrBoxEntitySensorDslTrainingStateIdle: String { return CoreStrings.tr("Core", "component::sfr_box::entity::sensor::dsl_training::state::idle") }
  /// Closed
  public static var componentShellyEntitySensorValveStatusStateClosed: String { return CoreStrings.tr("Core", "component::shelly::entity::sensor::valve_status::state::closed") }
  /// Active (uses more device battery, fastest updates)
  public static var componentShellySelectorBleScannerModeOptionsActive: String { return CoreStrings.tr("Core", "component::shelly::selector::ble_scanner_mode::options::active") }
  /// Disabled
  public static var componentShellySelectorBleScannerModeOptionsDisabled: String { return CoreStrings.tr("Core", "component::shelly::selector::ble_scanner_mode::options::disabled") }
  /// Off
  public static var componentSirenEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::siren::entity_component::_::state::off") }
  /// On
  public static var componentSirenEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::siren::entity_component::_::state::on") }
  /// Siren
  public static var componentSirenTitle: String { return CoreStrings.tr("Core", "component::siren::title") }
  /// Sleep
  public static var componentStarlinkEntityBinarySensorPowerSaveIdleName: String { return CoreStrings.tr("Core", "component::starlink::entity::binary_sensor::power_save_idle::name") }
  /// Above horizon
  public static var componentSunEntityComponentStateAboveHorizon: String { return CoreStrings.tr("Core", "component::sun::entity_component::_::state::above_horizon") }
  /// Below horizon
  public static var componentSunEntityComponentStateBelowHorizon: String { return CoreStrings.tr("Core", "component::sun::entity_component::_::state::below_horizon") }
  /// Sun
  public static var componentSunTitle: String { return CoreStrings.tr("Core", "component::sun::title") }
  /// Off
  public static var componentSwitchEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::switch::entity_component::_::state::off") }
  /// On
  public static var componentSwitchEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::switch::entity_component::_::state::on") }
  /// Switch
  public static var componentSwitchTitle: String { return CoreStrings.tr("Core", "component::switch::title") }
  /// Tag
  public static var componentTagTitle: String { return CoreStrings.tr("Core", "component::tag::title") }
  /// Off
  public static var componentTessieEntitySelectClimateStateSeatHeaterLeftStateOff: String { return CoreStrings.tr("Core", "component::tessie::entity::select::climate_state_seat_heater_left::state::off") }
  /// Off
  public static var componentTessieEntitySelectClimateStateSeatHeaterRearCenterStateOff: String { return CoreStrings.tr("Core", "component::tessie::entity::select::climate_state_seat_heater_rear_center::state::off") }
  /// Off
  public static var componentTessieEntitySelectClimateStateSeatHeaterRearLeftStateOff: String { return CoreStrings.tr("Core", "component::tessie::entity::select::climate_state_seat_heater_rear_left::state::off") }
  /// Off
  public static var componentTessieEntitySelectClimateStateSeatHeaterRearRightStateOff: String { return CoreStrings.tr("Core", "component::tessie::entity::select::climate_state_seat_heater_rear_right::state::off") }
  /// Off
  public static var componentTessieEntitySelectClimateStateSeatHeaterRightStateOff: String { return CoreStrings.tr("Core", "component::tessie::entity::select::climate_state_seat_heater_right::state::off") }
  /// Off
  public static var componentTessieEntitySelectClimateStateSeatHeaterThirdRowLeftStateOff: String { return CoreStrings.tr("Core", "component::tessie::entity::select::climate_state_seat_heater_third_row_left::state::off") }
  /// Off
  public static var componentTessieEntitySelectClimateStateSeatHeaterThirdRowRightStateOff: String { return CoreStrings.tr("Core", "component::tessie::entity::select::climate_state_seat_heater_third_row_right::state::off") }
  /// Text
  public static var componentTextTitle: String { return CoreStrings.tr("Core", "component::text::title") }
  /// Time
  public static var componentTimeTitle: String { return CoreStrings.tr("Core", "component::time::title") }
  /// Active
  public static var componentTimerEntityComponentStateActive: String { return CoreStrings.tr("Core", "component::timer::entity_component::_::state::active") }
  /// Idle
  public static var componentTimerEntityComponentStateIdle: String { return CoreStrings.tr("Core", "component::timer::entity_component::_::state::idle") }
  /// Paused
  public static var componentTimerEntityComponentStatePaused: String { return CoreStrings.tr("Core", "component::timer::entity_component::_::state::paused") }
  /// No
  public static var componentTimerEntityComponentStateAttributesEditableStateFalse: String { return CoreStrings.tr("Core", "component::timer::entity_component::_::state_attributes::editable::state::false") }
  /// Yes
  public static var componentTimerEntityComponentStateAttributesEditableStateTrue: String { return CoreStrings.tr("Core", "component::timer::entity_component::_::state_attributes::editable::state::true") }
  /// Timer
  public static var componentTimerTitle: String { return CoreStrings.tr("Core", "component::timer::title") }
  /// To-do list
  public static var componentTodoTitle: String { return CoreStrings.tr("Core", "component::todo::title") }
  /// Idle
  public static var componentTransmissionEntitySensorTransmissionStatusStateIdle: String { return CoreStrings.tr("Core", "component::transmission::entity::sensor::transmission_status::state::idle") }
  /// Disabled
  public static var componentTuyaEntitySelectBasicAntiFlickerState0: String { return CoreStrings.tr("Core", "component::tuya::entity::select::basic_anti_flicker::state:::0") }
  /// Off
  public static var componentTuyaEntitySelectBasicNightvisionState1: String { return CoreStrings.tr("Core", "component::tuya::entity::select::basic_nightvision::state:::1") }
  /// On
  public static var componentTuyaEntitySelectBasicNightvisionState2: String { return CoreStrings.tr("Core", "component::tuya::entity::select::basic_nightvision::state:::2") }
  /// Off
  public static var componentTuyaEntitySelectLightModeStateNone: String { return CoreStrings.tr("Core", "component::tuya::entity::select::light_mode::state::none") }
  /// Off
  public static var componentTuyaEntitySelectRelayStatusStateOff: String { return CoreStrings.tr("Core", "component::tuya::entity::select::relay_status::state::off") }
  /// On
  public static var componentTuyaEntitySelectRelayStatusStateOn: String { return CoreStrings.tr("Core", "component::tuya::entity::select::relay_status::state::on") }
  /// Off
  public static var componentTuyaEntitySelectRelayStatusStatePowerOff: String { return CoreStrings.tr("Core", "component::tuya::entity::select::relay_status::state::power_off") }
  /// On
  public static var componentTuyaEntitySelectRelayStatusStatePowerOn: String { return CoreStrings.tr("Core", "component::tuya::entity::select::relay_status::state::power_on") }
  /// Closed
  public static var componentTuyaEntitySelectVacuumCisternStateClosed: String { return CoreStrings.tr("Core", "component::tuya::entity::select::vacuum_cistern::state::closed") }
  /// Standby
  public static var componentTuyaEntitySelectVacuumModeStateStandby: String { return CoreStrings.tr("Core", "component::tuya::entity::select::vacuum_mode::state::standby") }
  /// Standby
  public static var componentTuyaEntitySensorSousVideStatusStateStandby: String { return CoreStrings.tr("Core", "component::tuya::entity::sensor::sous_vide_status::state::standby") }
  /// Off
  public static var componentTuyaPlatformSelectStateTuyaLightModeNone: String { return CoreStrings.tr("Core", "component::tuya::platform::select::state::tuya__light_mode::none") }
  /// Off
  public static var componentTuyaPlatformSelectStateTuyaRelayStatusOff: String { return CoreStrings.tr("Core", "component::tuya::platform::select::state::tuya__relay_status::off") }
  /// On
  public static var componentTuyaPlatformSelectStateTuyaRelayStatusOn: String { return CoreStrings.tr("Core", "component::tuya::platform::select::state::tuya__relay_status::on") }
  /// Off
  public static var componentTuyaPlatformSelectStateTuyaRelayStatusPowerOff: String { return CoreStrings.tr("Core", "component::tuya::platform::select::state::tuya__relay_status::power_off") }
  /// On
  public static var componentTuyaPlatformSelectStateTuyaRelayStatusPowerOn: String { return CoreStrings.tr("Core", "component::tuya::platform::select::state::tuya__relay_status::power_on") }
  /// Closed
  public static var componentTuyaPlatformSelectStateTuyaVacuumCisternClosed: String { return CoreStrings.tr("Core", "component::tuya::platform::select::state::tuya__vacuum_cistern::closed") }
  /// Up-to-date
  public static var componentUpdateEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::update::entity_component::_::state::off") }
  /// Update available
  public static var componentUpdateEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::update::entity_component::_::state::on") }
  /// No
  public static var componentUpdateEntityComponentStateAttributesAutoUpdateStateFalse: String { return CoreStrings.tr("Core", "component::update::entity_component::_::state_attributes::auto_update::state::false") }
  /// Yes
  public static var componentUpdateEntityComponentStateAttributesAutoUpdateStateTrue: String { return CoreStrings.tr("Core", "component::update::entity_component::_::state_attributes::auto_update::state::true") }
  /// No
  public static var componentUpdateEntityComponentStateAttributesInProgressStateFalse: String { return CoreStrings.tr("Core", "component::update::entity_component::_::state_attributes::in_progress::state::false") }
  /// Yes
  public static var componentUpdateEntityComponentStateAttributesInProgressStateTrue: String { return CoreStrings.tr("Core", "component::update::entity_component::_::state_attributes::in_progress::state::true") }
  /// Update
  public static var componentUpdateTitle: String { return CoreStrings.tr("Core", "component::update::title") }
  /// Cleaning
  public static var componentVacuumEntityComponentStateCleaning: String { return CoreStrings.tr("Core", "component::vacuum::entity_component::_::state::cleaning") }
  /// Docked
  public static var componentVacuumEntityComponentStateDocked: String { return CoreStrings.tr("Core", "component::vacuum::entity_component::_::state::docked") }
  /// Error
  public static var componentVacuumEntityComponentStateError: String { return CoreStrings.tr("Core", "component::vacuum::entity_component::_::state::error") }
  /// Idle
  public static var componentVacuumEntityComponentStateIdle: String { return CoreStrings.tr("Core", "component::vacuum::entity_component::_::state::idle") }
  /// Off
  public static var componentVacuumEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::vacuum::entity_component::_::state::off") }
  /// On
  public static var componentVacuumEntityComponentStateOn: String { return CoreStrings.tr("Core", "component::vacuum::entity_component::_::state::on") }
  /// Paused
  public static var componentVacuumEntityComponentStatePaused: String { return CoreStrings.tr("Core", "component::vacuum::entity_component::_::state::paused") }
  /// Returning to dock
  public static var componentVacuumEntityComponentStateReturning: String { return CoreStrings.tr("Core", "component::vacuum::entity_component::_::state::returning") }
  /// Vacuum
  public static var componentVacuumTitle: String { return CoreStrings.tr("Core", "component::vacuum::title") }
  /// Closed
  public static var componentValveEntityComponentStateClosed: String { return CoreStrings.tr("Core", "component::valve::entity_component::_::state::closed") }
  /// Closing
  public static var componentValveEntityComponentStateClosing: String { return CoreStrings.tr("Core", "component::valve::entity_component::_::state::closing") }
  /// Open
  public static var componentValveEntityComponentStateOpen: String { return CoreStrings.tr("Core", "component::valve::entity_component::_::state::open") }
  /// Opening
  public static var componentValveEntityComponentStateOpening: String { return CoreStrings.tr("Core", "component::valve::entity_component::_::state::opening") }
  /// Stopped
  public static var componentValveEntityComponentStateStopped: String { return CoreStrings.tr("Core", "component::valve::entity_component::_::state::stopped") }
  /// Valve
  public static var componentValveTitle: String { return CoreStrings.tr("Core", "component::valve::title") }
  /// Eco
  public static var componentWaterHeaterEntityComponentStateEco: String { return CoreStrings.tr("Core", "component::water_heater::entity_component::_::state::eco") }
  /// Electric
  public static var componentWaterHeaterEntityComponentStateElectric: String { return CoreStrings.tr("Core", "component::water_heater::entity_component::_::state::electric") }
  /// Gas
  public static var componentWaterHeaterEntityComponentStateGas: String { return CoreStrings.tr("Core", "component::water_heater::entity_component::_::state::gas") }
  /// Heat pump
  public static var componentWaterHeaterEntityComponentStateHeatPump: String { return CoreStrings.tr("Core", "component::water_heater::entity_component::_::state::heat_pump") }
  /// High demand
  public static var componentWaterHeaterEntityComponentStateHighDemand: String { return CoreStrings.tr("Core", "component::water_heater::entity_component::_::state::high_demand") }
  /// Off
  public static var componentWaterHeaterEntityComponentStateOff: String { return CoreStrings.tr("Core", "component::water_heater::entity_component::_::state::off") }
  /// Performance
  public static var componentWaterHeaterEntityComponentStatePerformance: String { return CoreStrings.tr("Core", "component::water_heater::entity_component::_::state::performance") }
  /// Off
  public static var componentWaterHeaterEntityComponentStateAttributesAwayModeStateOff: String { return CoreStrings.tr("Core", "component::water_heater::entity_component::_::state_attributes::away_mode::state::off") }
  /// On
  public static var componentWaterHeaterEntityComponentStateAttributesAwayModeStateOn: String { return CoreStrings.tr("Core", "component::water_heater::entity_component::_::state_attributes::away_mode::state::on") }
  /// Water heater
  public static var componentWaterHeaterTitle: String { return CoreStrings.tr("Core", "component::water_heater::title") }
  /// Clear, night
  public static var componentWeatherEntityComponentStateClearNight: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::clear-night") }
  /// Cloudy
  public static var componentWeatherEntityComponentStateCloudy: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::cloudy") }
  /// Exceptional
  public static var componentWeatherEntityComponentStateExceptional: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::exceptional") }
  /// Fog
  public static var componentWeatherEntityComponentStateFog: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::fog") }
  /// Hail
  public static var componentWeatherEntityComponentStateHail: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::hail") }
  /// Lightning
  public static var componentWeatherEntityComponentStateLightning: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::lightning") }
  /// Lightning, rainy
  public static var componentWeatherEntityComponentStateLightningRainy: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::lightning-rainy") }
  /// Partly cloudy
  public static var componentWeatherEntityComponentStatePartlycloudy: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::partlycloudy") }
  /// Pouring
  public static var componentWeatherEntityComponentStatePouring: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::pouring") }
  /// Rainy
  public static var componentWeatherEntityComponentStateRainy: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::rainy") }
  /// Snowy
  public static var componentWeatherEntityComponentStateSnowy: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::snowy") }
  /// Snowy, rainy
  public static var componentWeatherEntityComponentStateSnowyRainy: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::snowy-rainy") }
  /// Sunny
  public static var componentWeatherEntityComponentStateSunny: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::sunny") }
  /// Windy
  public static var componentWeatherEntityComponentStateWindy: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::windy") }
  /// Windy, cloudy
  public static var componentWeatherEntityComponentStateWindyVariant: String { return CoreStrings.tr("Core", "component::weather::entity_component::_::state::windy-variant") }
  /// Weather
  public static var componentWeatherTitle: String { return CoreStrings.tr("Core", "component::weather::title") }
  /// Paused
  public static var componentWhirlpoolEntitySensorWhirlpoolMachineStatePause: String { return CoreStrings.tr("Core", "component::whirlpool::entity::sensor::whirlpool_machine::state::pause") }
  /// Standby
  public static var componentWhirlpoolEntitySensorWhirlpoolMachineStateStandby: String { return CoreStrings.tr("Core", "component::whirlpool::entity::sensor::whirlpool_machine::state::standby") }
  /// Active
  public static var componentWhirlpoolEntitySensorWhirlpoolTankStateActive: String { return CoreStrings.tr("Core", "component::whirlpool::entity::sensor::whirlpool_tank::state::active") }
  /// Off
  public static var componentWledEntitySelectLiveOverrideState0: String { return CoreStrings.tr("Core", "component::wled::entity::select::live_override::state:::0") }
  /// On
  public static var componentWledEntitySelectLiveOverrideState1: String { return CoreStrings.tr("Core", "component::wled::entity::select::live_override::state:::1") }
  /// Off
  public static var componentWolflinkEntitySensorStateStateAus: String { return CoreStrings.tr("Core", "component::wolflink::entity::sensor::state::state::aus") }
  /// On
  public static var componentWolflinkEntitySensorStateStateEin: String { return CoreStrings.tr("Core", "component::wolflink::entity::sensor::state::state::ein") }
  /// Standby
  public static var componentWolflinkEntitySensorStateStateStandby: String { return CoreStrings.tr("Core", "component::wolflink::entity::sensor::state::state::standby") }
  /// Off
  public static var componentXiaomiMiioEntitySelectLedBrightnessStateOff: String { return CoreStrings.tr("Core", "component::xiaomi_miio::entity::select::led_brightness::state::off") }
  /// Enabled
  public static var componentYamahaServicesEnableOutputFieldsEnabledName: String { return CoreStrings.tr("Core", "component::yamaha::services::enable_output::fields::enabled::name") }
  /// Off
  public static var componentYamahaMusiccastEntitySelectZoneSleepStateOff: String { return CoreStrings.tr("Core", "component::yamaha_musiccast::entity::select::zone_sleep::state::off") }
  /// Off
  public static var componentYeelightSelectorActionOptionsOff: String { return CoreStrings.tr("Core", "component::yeelight::selector::action::options::off") }
  /// Off
  public static var componentYolinkEntitySensorPowerFailureAlarmStateOff: String { return CoreStrings.tr("Core", "component::yolink::entity::sensor::power_failure_alarm::state::off") }
  /// Disabled
  public static var componentYolinkEntitySensorPowerFailureAlarmBeepStateDisabled: String { return CoreStrings.tr("Core", "component::yolink::entity::sensor::power_failure_alarm_beep::state::disabled") }
  /// Enabled
  public static var componentYolinkEntitySensorPowerFailureAlarmBeepStateEnabled: String { return CoreStrings.tr("Core", "component::yolink::entity::sensor::power_failure_alarm_beep::state::enabled") }
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension CoreStrings {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg...) -> String {
    let format = Current.localized.string(key, table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}
