/// The kinds of media whose second line the frontend knows how to write: the values of a
/// player's `media_content_type` that `computeMediaDescription` tells apart.
public enum MediaContentType: String, CaseIterable {
    case music
    case image
    case playlist
    case tvShow = "tvshow"
    case channel
}
