import Foundation

/// What a row, a series or a node of an energy card is called, as the frontend builds it, left
/// for the app to put into words: names come from entities, metadata and translations the
/// runtime does not hold.
public indirect enum EnergyLabel: Hashable, Sendable {
    /// The statistic's own label: its entity's name, else its metadata name, else its id (the
    /// frontend's `getStatisticLabel`).
    case statistic(String)
    /// A meter named after its device: the device's name (with its parent device's), else the
    /// statistic's label (the frontend's `computeEnergyLabel` without a name set by the user).
    case device(String)
    /// A name the user set, shown as it is.
    case name(String)
    /// The home's name: the server's location name.
    case locationName
    /// A fixed phrase.
    case phrase(EnergyPhrase)
    /// A phrase with a name in it, such as "{name} charged".
    case phrased(EnergyPhrase, name: EnergyLabel)
    /// A label followed by a phrase in parentheses, such as "Heat pump (untracked)".
    case suffixed(EnergyLabel, EnergyPhrase)
}
