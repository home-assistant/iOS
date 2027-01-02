import Foundation

extension HALocation {
    /// The place a location selector's value is, `{latitude, longitude, radius}`: where Home
    /// Assistant is while the field has none.
    init(value: HADashboardValue?, selector: HADashboardLocationSelector, home: HALocation?) {
        guard let fields = value?.objectValue else {
            self.init(
                latitude: home?.latitude,
                longitude: home?.longitude,
                radius: selector.hasRadius ? HADashboardLocationSelector.defaultRadius : nil
            )
            return
        }
        self.init(
            latitude: fields["latitude"]?.doubleValue,
            longitude: fields["longitude"]?.doubleValue,
            radius: selector.hasRadius
                ? fields["radius"]?.doubleValue ?? HADashboardLocationSelector.defaultRadius
                : nil
        )
    }

    /// The value of a location selector for this place. A number that is empty is left out, for the
    /// server to say that it is missing; what else the value held stays.
    func value(changing value: HADashboardValue?) -> HADashboardValue {
        var fields = value?.objectValue ?? [:]
        fields["latitude"] = latitude.map(HADashboardValue.number)
        fields["longitude"] = longitude.map(HADashboardValue.number)
        fields["radius"] = radius.map(HADashboardValue.number)
        return .object(fields)
    }
}
