#if !os(watchOS)
import HAIconic

/// An area a vacuum can be sent to clean.
public struct HAMoreInfoVacuumArea: Identifiable, Equatable {
    public let id: String
    public let name: String
    public let icon: MaterialDesignIcons

    public init(id: String, name: String, icon: MaterialDesignIcons = .textureBoxIcon) {
        self.id = id
        self.name = name
        self.icon = icon
    }
}
#endif
