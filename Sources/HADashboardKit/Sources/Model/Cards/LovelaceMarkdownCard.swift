import Foundation

/// Markdown text: the frontend's `MarkdownCardConfig`.
public struct LovelaceMarkdownCard: Equatable, Sendable {
    /// The Markdown. It may hold a template; `{{ user }}` is the only one the home dashboard uses.
    public let content: String
    public let title: String?
    /// Draws the text alone, without a card around it.
    public let isTextOnly: Bool

    public init(value: LovelaceValue) {
        self.content = value["content"]?.stringValue ?? ""
        self.title = value["title"]?.stringValue
        self.isTextOnly = value["text_only"]?.boolValue ?? false
    }
}
