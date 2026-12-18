#if !os(watchOS)
import HAIconic
import SwiftUI

/// The energy dashboard's sticky footer: the frontend's `hui-energy-date-selection-card` holding
/// `hui-energy-period-selector`. One row: a calendar button, the period in words (a title, and the
/// year under it when it is not this one), and on the right Previous, Next and an overflow menu
/// with Now, Compare data, Combine sources and Download data.
///
/// Laid out by its own width as the frontend's is: from 425pt a filled "Now" button sits before the
/// arrows and the title is set at 20pt; narrower, "Now" moves into the menu and the title drops to
/// 14pt; under 275pt the arrows move into the menu too. The labels arrive formatted — how a period
/// reads depends on its shape and the locale, which are the app's business.
public struct HAEnergyDateSelection: View {
    @State private var width: CGFloat = 0
    private let title: String
    private let subtitle: String?
    private let labels: HAEnergyDateSelectionLabels
    private let isLoading: Bool
    private let isComparing: Bool
    private let allowsCompare: Bool
    private let isCombiningSources: Bool?
    private let onPickPeriod: () -> Void
    private let onNow: () -> Void
    private let onPrevious: () -> Void
    private let onNext: () -> Void
    private let onToggleCompare: () -> Void
    private let onToggleCombineSources: () -> Void
    private let onDownload: () -> Void
    private let background: HAEnergyDateSelectionBackground

    /// - Parameters:
    ///   - title: The period, e.g. "Fri, Dec 18", "December", "Oct–Dec".
    ///   - subtitle: The year(s), when the period is not in this year or spans two.
    ///   - isLoading: Shows a spinner at the end of the label while data is on its way.
    ///   - isComparing: Ticks "Compare data".
    ///   - allowsCompare: Disables "Compare data", the card's `disable_compare`.
    ///   - isCombiningSources: Ticks "Combine sources"; `nil` leaves the item out, as on the
    ///     Summary or without sources to combine.
    ///   - onPickPeriod: The calendar button or the label: open the date range picker.
    public init(
        title: String,
        subtitle: String? = nil,
        labels: HAEnergyDateSelectionLabels,
        isLoading: Bool = false,
        isComparing: Bool,
        allowsCompare: Bool = true,
        isCombiningSources: Bool? = nil,
        onPickPeriod: @escaping () -> Void,
        onNow: @escaping () -> Void,
        onPrevious: @escaping () -> Void,
        onNext: @escaping () -> Void,
        onToggleCompare: @escaping () -> Void,
        onToggleCombineSources: @escaping () -> Void = {},
        onDownload: @escaping () -> Void,
        background: HAEnergyDateSelectionBackground = .card
    ) {
        self.background = background
        self.title = title
        self.subtitle = subtitle
        self.labels = labels
        self.isLoading = isLoading
        self.isComparing = isComparing
        self.allowsCompare = allowsCompare
        self.isCombiningSources = isCombiningSources
        self.onPickPeriod = onPickPeriod
        self.onNow = onNow
        self.onPrevious = onPrevious
        self.onNext = onNext
        self.onToggleCompare = onToggleCompare
        self.onToggleCombineSources = onToggleCombineSources
        self.onDownload = onDownload
    }

    public var body: some View {
        // Before the first measurement the narrow layout is the safe guess on a phone.
        let isNarrow = width < 425
        let collapsesArrows = width > 0 && width < 275
        let previousIcon: MaterialDesignIcons = .chevronLeftIcon
        let nextIcon: MaterialDesignIcons = .chevronRightIcon

        backed {
            HStack(spacing: .zero) {
                Button(action: onPickPeriod) {
                    MaterialDesignIconsImage(icon: .calendarIcon, size: isNarrow ? 16 : 24)
                        .foregroundStyle(Color(uiColor: .label))
                        .frame(width: isNarrow ? 24 : 48, height: isNarrow ? 24 : 48)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(Text(labels.selectPeriod))
                .padding(.trailing, isNarrow ? DesignSystem.Spaces.half : 0)

                Button(action: onPickPeriod) {
                    VStack(alignment: .leading, spacing: .zero) {
                        Text(title)
                            .font(.system(size: isNarrow ? 14 : 20, weight: .medium))
                            .foregroundStyle(Color(uiColor: .label))
                        if let subtitle {
                            Text(subtitle)
                                .font(.system(size: isNarrow ? 12 : 14))
                                .foregroundStyle(Color(uiColor: .secondaryLabel))
                        }
                    }
                    .lineLimit(1)
                    .truncationMode(.tail)
                    .padding(.vertical, DesignSystem.Spaces.micro)
                    .padding(.trailing, DesignSystem.Spaces.one)
                    .frame(maxWidth: .infinity, minHeight: 40, alignment: .leading)
                    .overlay(alignment: .trailing) {
                        if isLoading {
                            ProgressView()
                                .controlSize(.small)
                                .padding(.trailing, DesignSystem.Spaces.one)
                                .transition(.opacity)
                        }
                    }
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .animation(.easeInOut(duration: 0.25), value: isLoading)

                if !isNarrow {
                    Button(action: onNow) {
                        Text(labels.now)
                            .font(.system(size: 14, weight: .medium))
                            // `--ha-button-theme-color: currentColor`: the text colour fills it.
                            .foregroundStyle(Color.haCardBackground)
                            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                            .frame(height: 32)
                            .background(Capsule().fill(Color(uiColor: .label)))
                    }
                    .buttonStyle(.plain)
                    .padding(.leading, DesignSystem.Spaces.one)
                    .fixedSize()
                }
                if !collapsesArrows {
                    Button(action: onPrevious) {
                        MaterialDesignIconsImage(icon: previousIcon, size: 24)
                            .flipsForRightToLeftLayoutDirection(true)
                            .foregroundStyle(Color(uiColor: .label))
                            .frame(width: 48, height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(labels.previous))
                    Button(action: onNext) {
                        MaterialDesignIconsImage(icon: nextIcon, size: 24)
                            .flipsForRightToLeftLayoutDirection(true)
                            .foregroundStyle(Color(uiColor: .label))
                            .frame(width: 48, height: 48)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(Text(labels.next))
                }
                Menu {
                    if collapsesArrows {
                        Button(action: onPrevious) {
                            Label {
                                Text(labels.previous)
                            } icon: {
                                MaterialDesignIconsImage.templateImage(icon: previousIcon, size: 24)
                            }
                        }
                        Button(action: onNext) {
                            Label {
                                Text(labels.next)
                            } icon: {
                                MaterialDesignIconsImage.templateImage(icon: nextIcon, size: 24)
                            }
                        }
                    }
                    if isNarrow {
                        Button(action: onNow) {
                            Label {
                                Text(labels.now)
                            } icon: {
                                MaterialDesignIconsImage.templateImage(icon: .homeClockIcon, size: 24)
                            }
                        }
                    }
                    Button(action: onToggleCompare) {
                        Label {
                            Text(labels.compare)
                        } icon: {
                            MaterialDesignIconsImage.templateImage(
                                icon: isComparing ? .checkboxOutlineIcon : .checkboxBlankOutlineIcon,
                                size: 24
                            )
                        }
                    }
                    .disabled(!allowsCompare)
                    .accessibilityAddTraits(isComparing ? .isSelected : [])
                    if let isCombiningSources {
                        Button(action: onToggleCombineSources) {
                            Label {
                                Text(labels.combineSources)
                            } icon: {
                                MaterialDesignIconsImage.templateImage(
                                    icon: isCombiningSources ? .checkboxOutlineIcon : .checkboxBlankOutlineIcon,
                                    size: 24
                                )
                            }
                        }
                        .accessibilityAddTraits(isCombiningSources ? .isSelected : [])
                    }
                    Button(action: onDownload) {
                        Label {
                            Text(labels.downloadData)
                        } icon: {
                            MaterialDesignIconsImage.templateImage(icon: .downloadIcon, size: 24)
                        }
                    }
                } label: {
                    MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                        .foregroundStyle(Color(uiColor: .label))
                        .frame(width: 48, height: 48)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(Text(labels.moreOptions))
            }
            .padding(.horizontal, DesignSystem.Spaces.two)
            .padding(.vertical, DesignSystem.Spaces.half)
            // A footer card is one 56pt grid row, its content centred in it.
            .frame(minHeight: 56)
        }
        .onGeometryChange(for: CGFloat.self, of: { $0.size.width }, action: { width = $0 })
    }

    /// The row on its card, or on glass.
    @ViewBuilder
    private func backed(@ViewBuilder _ content: () -> some View) -> some View {
        switch background {
        case .card:
            HACard(raised: true, content: content)
        case .glass:
            if #available(iOS 26.0, *) {
                content()
                    .glassEffect(.regular, in: Capsule())
            } else {
                content()
                    .background(.regularMaterial, in: Capsule())
            }
        }
    }
}

private let sampleLabels = HAEnergyDateSelectionLabels(
    selectPeriod: "Select time period",
    now: "Now",
    previous: "Previous",
    next: "Next",
    moreOptions: "More options",
    compare: "Compare data",
    combineSources: "Combine sources",
    downloadData: "Download data"
)

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAEnergyDateSelection(
            title: "Fri, Dec 18",
            labels: sampleLabels,
            isComparing: false,
            onPickPeriod: {},
            onNow: {},
            onPrevious: {},
            onNext: {},
            onToggleCompare: {},
            onDownload: {}
        )
        .frame(width: 386)
        HAEnergyDateSelection(
            title: "Oct–Dec",
            subtitle: "2025",
            labels: sampleLabels,
            isLoading: true,
            isComparing: true,
            isCombiningSources: false,
            onPickPeriod: {},
            onNow: {},
            onPrevious: {},
            onNext: {},
            onToggleCompare: {},
            onDownload: {}
        )
        .frame(width: 600)
        HAEnergyDateSelection(
            title: "December",
            labels: sampleLabels,
            isComparing: false,
            onPickPeriod: {},
            onNow: {},
            onPrevious: {},
            onNext: {},
            onToggleCompare: {},
            onDownload: {}
        )
        .frame(width: 260)
        HAEnergyDateSelection(
            title: "Fri, Dec 18",
            labels: sampleLabels,
            isComparing: false,
            onPickPeriod: {},
            onNow: {},
            onPrevious: {},
            onNext: {},
            onToggleCompare: {},
            onDownload: {},
            background: .glass
        )
        .frame(width: 386)
    }
    .padding()
    .background(Color.haNeutralQuietFill)
}

extension HAEnergyDateSelection: FrontendComponent {
    public static var frontendComponentName: String { "hui-energy-date-selection-card" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
