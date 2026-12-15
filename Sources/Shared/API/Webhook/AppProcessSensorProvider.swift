/// A provider whose state lives only in the app process's memory, such as kiosk mode or the camera.
///
/// App extensions like Local Push send sensor updates too, but with their own copy of `Current`, where this
/// state is never set and reads as its defaults. They leave these providers out, so they never overwrite
/// what the app reported.
public protocol AppProcessSensorProvider: SensorProvider {}
