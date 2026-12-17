import Foundation

/// The fields of an entity's registry entry that decide how it reads, from the frontend's
/// `EntityRegistryDisplayEntry` (`hass.entities`, the server's `config/entity_registry/list_for_display`).
public struct EntityRegistryDisplayEntry: Hashable, Sendable {
    /// The number of decimals the user or the integration wants the state shown with (`dp`).
    public var displayPrecision: Int?
    /// The key the integration's translations for this entity are filed under (`tk`).
    public var translationKey: String?
    /// The integration that provides the entity (`pl`), the other half of where its translations
    /// are.
    public var platform: String?

    public init(displayPrecision: Int? = nil, translationKey: String? = nil, platform: String? = nil) {
        self.displayPrecision = displayPrecision
        self.translationKey = translationKey
        self.platform = platform
    }
}
