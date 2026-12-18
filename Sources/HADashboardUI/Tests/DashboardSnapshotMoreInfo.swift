/// The entities whose details the snapshot tests draw: one of each domain with controls of its
/// own, and a sensor, whose details are its row over its history.
enum DashboardSnapshotMoreInfo: String, CaseIterable {
    case light = "light.ceiling"
    case climate = "climate.living_room"
    case cover = "cover.blinds"
    case fan = "fan.bedroom"
    case lock = "lock.front_door"
    case mediaPlayer = "media_player.living_room"
    case alarmControlPanel = "alarm_control_panel.home"
    case `switch` = "switch.coffee_machine"
    case vacuum = "vacuum.robot"
    case sensor = "sensor.living_room_temperature"
}
