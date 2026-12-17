import Foundation

/// The frontend's `hass.localize`, in the two halves its keys come from.
///
/// The words of entities ("Detected", "Heat", "Ridiculous speed") are translated by integrations
/// and fetched from the server (`frontend/get_translations`, categories `entity` and
/// `entity_component`). The few words the frontend has of its own are in ``FrontendStringKey``.
public struct FrontendLocalization {
    /// Looks up a key of the server's translations, such as
    /// `component.binary_sensor.entity_component.motion.state.on`. See ``BackendTranslationKey``
    /// for the keys that are asked for.
    public var backend: (String) -> String?
    /// Translates one of the frontend's own strings. Returning `nil` uses the English text.
    public var frontend: (FrontendStringKey) -> String?

    public init(
        backend: @escaping (String) -> String?,
        frontend: @escaping (FrontendStringKey) -> String? = { _ in nil }
    ) {
        self.backend = backend
        self.frontend = frontend
    }

    /// The translation of a server key. An empty translation counts as none, as it does for the
    /// frontend's `localize(key) || fallback`.
    public func localize(_ key: String) -> String? {
        guard let translation = backend(key), !translation.isEmpty else {
            return nil
        }
        return translation
    }

    /// The text of one of the frontend's own strings: the caller's translation, or the English.
    public func string(_ key: FrontendStringKey) -> String {
        guard let translation = frontend(key), !translation.isEmpty else {
            return key.englishDefault
        }
        return translation
    }
}
