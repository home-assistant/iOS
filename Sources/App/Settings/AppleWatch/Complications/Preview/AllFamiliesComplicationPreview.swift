#if os(iOS)
import Shared
import SwiftUI

/// Shows the complication in all four WidgetKit families at once, arranged like an Apple Watch face,
/// so the user sees every size simultaneously instead of flipping a size picker. Fetches the entity
/// state once and renders every family from that single fetch.
///
/// With `showsOnlySelectedFamily` it instead renders just the selected family, centered and zoomed
/// to fit a compact fake watch screen — the shape used by the floating (picture-in-picture) preview.
struct AllFamiliesComplicationPreview: View {
    let config: WatchComplicationConfig
    let server: Server
    /// The family shown by the single-family (floating) mode — the size being customized, driven by
    /// the editor's segmented size picker. The full face ignores it and shows every family equally.
    let selectedFamily: WatchComplicationConfig.Family
    var showsOnlySelectedFamily = false

    /// Outer bezel radius of the compact single-family face — exposed so the floating panel's
    /// chrome can use a concentric radius that matches the fake watch shape.
    static let compactBezelCornerRadius: CGFloat = 46

    /// Fake-screen size for the compact single-family face. Rectangular and inline are wide and short,
    /// so they get a landscape screen that lets their content render much bigger; the round families
    /// keep the tall portrait screen that matches a watch face.
    static func compactScreenSize(for family: WatchComplicationConfig.Family) -> CGSize {
        switch family {
        case .rectangular, .inline: return CGSize(width: 220, height: 132)
        case .circular, .corner: return CGSize(width: 140, height: 176)
        }
    }

    /// Reports the entity's unit (nil when none), so the editor can offer the "Show unit" toggle.
    var onUnit: (String?) -> Void = { _ in }
    /// Reports the entity's attribute names (sorted), offered as value sources.
    var onAttributes: ([String]) -> Void = { _ in }
    /// Reports whether the current value (state or chosen attribute) is numeric, so the editor can hide
    /// the decimals picker for non-numeric values.
    var onValueIsNumeric: (Bool) -> Void = { _ in }
    /// How long after the last edit builder templates are (re-)evaluated.
    private static let templateDebounce: TimeInterval = 2

    @State private var entityState = ""
    @State private var entityAttributes: [String: Any] = [:]
    @State private var isFetching = false
    @State private var lastFetchKey: String?
    /// Whether the initial (post-mount) evaluation already ran — see the `task` in `body`.
    @State private var hasEvaluated = false
    /// Natural size of the selected family's preview, measured to compute the zoom-to-fit scale in
    /// the single-family (floating) mode.
    @State private var selectedPreviewSize: CGSize = .zero

    // Template rendering, used only for the custom-template kind.
    @StateObject private var valueRenderer: TemplateRenderer
    @StateObject private var gaugeRenderer: TemplateRenderer
    @StateObject private var gaugeColorRenderer: TemplateRenderer
    @StateObject private var iconColorRenderer: TemplateRenderer
    @StateObject private var textColorRenderer: TemplateRenderer
    @StateObject private var circularMinRenderer: TemplateRenderer
    @StateObject private var circularMaxRenderer: TemplateRenderer
    @StateObject private var cornerMinRenderer: TemplateRenderer
    @StateObject private var cornerMaxRenderer: TemplateRenderer
    @StateObject private var rectangularMinRenderer: TemplateRenderer
    @StateObject private var rectangularMaxRenderer: TemplateRenderer
    /// Templates the customized slots carry, which the watch renders too. How many there are depends
    /// on the user's formulas, so they share a group instead of fixed renderers.
    @StateObject private var slotRenderers: TemplateRendererGroup

    init(
        config: WatchComplicationConfig,
        server: Server,
        selectedFamily: WatchComplicationConfig.Family,
        showsOnlySelectedFamily: Bool = false,
        onUnit: @escaping (String?) -> Void = { _ in },
        onAttributes: @escaping ([String]) -> Void = { _ in },
        onValueIsNumeric: @escaping (Bool) -> Void = { _ in }
    ) {
        self.config = config
        self.server = server
        self.selectedFamily = selectedFamily
        self.showsOnlySelectedFamily = showsOnlySelectedFamily
        self.onUnit = onUnit
        self.onAttributes = onAttributes
        self.onValueIsNumeric = onValueIsNumeric
        let makeRenderer = { TemplateRenderer(server: server, debounceInterval: Self.templateDebounce) }
        _valueRenderer = StateObject(wrappedValue: makeRenderer())
        _gaugeRenderer = StateObject(wrappedValue: makeRenderer())
        _gaugeColorRenderer = StateObject(wrappedValue: makeRenderer())
        _iconColorRenderer = StateObject(wrappedValue: makeRenderer())
        _textColorRenderer = StateObject(wrappedValue: makeRenderer())
        _circularMinRenderer = StateObject(wrappedValue: makeRenderer())
        _circularMaxRenderer = StateObject(wrappedValue: makeRenderer())
        _cornerMinRenderer = StateObject(wrappedValue: makeRenderer())
        _cornerMaxRenderer = StateObject(wrappedValue: makeRenderer())
        _rectangularMinRenderer = StateObject(wrappedValue: makeRenderer())
        _rectangularMaxRenderer = StateObject(wrappedValue: makeRenderer())
        _slotRenderers = StateObject(wrappedValue: TemplateRendererGroup(makeRenderer: makeRenderer))
    }

    private var fetchKey: String {
        [
            config.kind.rawValue, config.serverId, config.entityId ?? "",
            config.customTextTemplate ?? "", config.customGaugeTemplate ?? "",
            config.customGaugeColorTemplate ?? "", config.customIconColorTemplate ?? "",
            config.customTextColorTemplate ?? "",
            labelRenderers.map { $0.0 ?? "" }.joined(separator: "|"),
            slotTemplates.sorted().joined(separator: "|"),
        ].joined(separator: "|")
    }

    /// Slot templates other than the main text template, which `valueRenderer` already renders.
    private var slotTemplates: Set<String> {
        config.slotTemplates.subtracting([config.customTextTemplate ?? ""])
    }

    private var labelRenderers: [(String?, TemplateRenderer)] {
        let circular = config.options(for: .circular)
        let corner = config.options(for: .corner)
        let rectangular = config.options(for: .rectangular)
        return [
            (circular.minLabelTemplate, circularMinRenderer), (circular.maxLabelTemplate, circularMaxRenderer),
            (corner.minLabelTemplate, cornerMinRenderer), (corner.maxLabelTemplate, cornerMaxRenderer),
            (rectangular.minLabelTemplate, rectangularMinRenderer),
            (rectangular.maxLabelTemplate, rectangularMaxRenderer),
        ]
    }

    private var renderedLabelTemplates: [String: String] {
        labelRenderers.reduce(into: [:]) { result, item in
            if let template = item.0, case let .success(rendered) = item.1.output {
                result[template] = rendered
            }
        }
    }

    /// A color renderer's evaluated color, normalized — nil while loading, on failure, or when the
    /// render isn't a valid hex string. Overrides its static color, like on the watch.
    private func evaluatedHex(_ renderer: TemplateRenderer) -> String? {
        guard case let .success(rendered) = renderer.output, !rendered.isEmpty else { return nil }
        return WatchComplicationConfig.normalizedHexColor(from: rendered)
    }

    /// True before the user has chosen a data source — the preview then shows sample (mock) content.
    private var isUnconfigured: Bool {
        switch config.kind {
        case .entity: return config.entityId == nil
        case .customTemplate:
            return (config.customTextTemplate ?? "").isEmpty && (config.customGaugeTemplate ?? "").isEmpty
        }
    }

    var body: some View {
        Group {
            if showsOnlySelectedFamily {
                // Compact single-family face for the floating preview: the current family only,
                // centered and zoomed to fit the screen. Wide, short families (rectangular / inline)
                // get a landscape screen so their content can render much larger than in the tall
                // portrait screen the round families use.
                let screenSize = Self.compactScreenSize(for: selectedFamily)
                let available = CGSize(width: screenSize.width - 24, height: screenSize.height - 24)
                // Capped so tiny content (e.g. the inline capsule) isn't blown up absurdly.
                let fitScale: CGFloat = selectedPreviewSize == .zero ? 1 : min(
                    1.5,
                    available.width / max(selectedPreviewSize.width, 1),
                    available.height / max(selectedPreviewSize.height, 1)
                )
                ZStack {
                    RoundedRectangle(cornerRadius: Self.compactBezelCornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(white: 0.28), Color(white: 0.1)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: screenSize.width + 16, height: screenSize.height + 16)

                    RoundedRectangle(cornerRadius: 40, style: .continuous)
                        .fill(Color.black)
                        .frame(width: screenSize.width, height: screenSize.height)
                        .overlay {
                            preview(for: selectedFamily)
                                // Ideal size, so flexible content (the inline capsule) isn't squashed
                                // by the small screen proposal before it gets scaled to fit.
                                .fixedSize()
                                .background(
                                    GeometryReader { proxy in
                                        Color.clear
                                            .onAppear { selectedPreviewSize = proxy.size }
                                            .onChange(of: proxy.size) { newSize in
                                                selectedPreviewSize = newSize
                                            }
                                    }
                                )
                                .scaleEffect(fitScale)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 40, style: .continuous))
                }
            } else {
                ZStack(alignment: .topTrailing) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 72, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(white: 0.28), Color(white: 0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 244, height: 300)
                            .shadow(color: .black.opacity(0.25), radius: 14, y: 8)

                        RoundedRectangle(cornerRadius: 64, style: .continuous)
                            .stroke(Color.white.opacity(0.18), lineWidth: 1)
                            .frame(width: 230, height: 286)

                        RoundedRectangle(cornerRadius: 58, style: .continuous)
                            .fill(Color.black)
                            .frame(width: 214, height: 270)
                            .overlay {
                                ZStack {
                                    preview(for: .circular)
                                        .position(x: 58, y: 68)
                                    preview(for: .corner)
                                        .position(x: 156, y: 68)
                                    preview(for: .rectangular)
                                        .position(x: 107, y: 148)
                                    preview(for: .inline)
                                        .position(x: 107, y: 226)
                                }
                                .frame(width: 214, height: 270)
                                .clipShape(RoundedRectangle(cornerRadius: 58, style: .continuous))
                            }
                    }
                    .frame(width: 260, height: 316)

                    if isFetching {
                        ProgressView()
                            .controlSize(.small)
                            .tint(.white)
                            .padding(DesignSystem.Spaces.two)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DesignSystem.Spaces.two)
            }
        }
        .environment(\.colorScheme, .dark)
        // Re-run the fetch/render whenever a fetch input changes (entity, server, kind, template) —
        // reliably, so the preview updates on entity change without needing to tap a family first.
        // The first evaluation after (re)mounting skips the typing debounce, so the preview shows
        // rendered results promptly (Form recycles this row while the user edits further down).
        .task(id: fetchKey) {
            refresh(skipInitialDelay: !hasEvaluated)
            hasEvaluated = true
        }
    }

    @ViewBuilder
    private func preview(for family: WatchComplicationConfig.Family) -> some View {
        let context = context(for: family)
        switch family {
        case .circular: CircularComplicationPreview(context: context)
        case .corner: CornerComplicationPreview(context: context)
        case .rectangular: RectangularComplicationPreview(context: context)
        case .inline: InlineComplicationPreview(context: context)
        }
    }

    private func context(for family: WatchComplicationConfig.Family) -> ComplicationRenderContext {
        if isUnconfigured {
            return .mock(config: config, family: family)
        }
        switch config.kind {
        case .entity:
            return .entity(config: config, family: family, state: entityState, attributes: entityAttributes)
        case .customTemplate:
            var familyConfig = config
            familyConfig.widgetFamily = family
            // Rendered color templates override their static colors, like on the watch.
            var options = familyConfig.options(for: family)
            if let hex = evaluatedHex(gaugeColorRenderer) { options.tint = hex }
            if let hex = evaluatedHex(textColorRenderer) { options.textColor = hex }
            familyConfig.setOptions(options, for: family)
            let value: String = {
                if case let .success(rendered) = valueRenderer.output { return rendered }
                return ""
            }()
            let fraction: Double? = {
                guard case let .success(rendered) = gaugeRenderer.output,
                      let raw = WatchComplication.percentileNumber(from: rendered) else { return nil }
                return min(max(Double(raw), 0), 1)
            }()
            var iconImage: Image?
            if familyConfig.isSlotVisible(.icon, for: family) {
                // No icon chosen yet still renders the shared placeholder, like on the watch.
                let icon = config.iconName.map { MaterialDesignIcons(serversideValueNamed: $0) }
                    ?? ComplicationRenderContext.placeholderIcon
                let color = (evaluatedHex(iconColorRenderer) ?? config.iconColor).map { UIColor(hex: $0) } ?? .white
                iconImage = Image(uiImage: icon.image(ofSize: CGSize(width: 64, height: 64), color: color))
            }
            return ComplicationRenderContext(
                config: familyConfig,
                value: value,
                fraction: fraction,
                iconImage: iconImage,
                // The slot formulas resolve every template through this lookup, the display-name
                // template included; a template missing here renders its slot empty.
                renderedTemplates: renderedLabelTemplates
                    .merging(slotRenderers.rendered, uniquingKeysWith: { label, _ in label })
                    .merging(
                        config.customTextTemplate.map { [$0: value] } ?? [:],
                        uniquingKeysWith: { _, main in main }
                    )
            )
        }
    }

    // MARK: - Data loading

    private func refresh(skipInitialDelay: Bool = false) {
        switch config.kind {
        case .entity:
            if fetchKey != lastFetchKey {
                fetchEntityState()
            } else {
                reportDerived()
            }
        case .customTemplate:
            valueRenderer.updateTemplate(config.customTextTemplate ?? "", skipDelay: skipInitialDelay)
            gaugeRenderer.updateTemplate(config.customGaugeTemplate ?? "", skipDelay: skipInitialDelay)
            gaugeColorRenderer.updateTemplate(config.customGaugeColorTemplate ?? "", skipDelay: skipInitialDelay)
            iconColorRenderer.updateTemplate(config.customIconColorTemplate ?? "", skipDelay: skipInitialDelay)
            textColorRenderer.updateTemplate(config.customTextColorTemplate ?? "", skipDelay: skipInitialDelay)
            for (template, renderer) in labelRenderers {
                renderer.updateTemplate(template ?? "", skipDelay: skipInitialDelay)
            }
            slotRenderers.update(templates: slotTemplates, skipDelay: skipInitialDelay)
        }
    }

    private func reportDerived() {
        let resolvedUnit: String? = config.valueAttribute.flatMap {
            WatchComplicationConfig.attributeUnit(
                attribute: $0,
                attributes: entityAttributes,
                domain: config.entityId?.components(separatedBy: ".").first
            )
        } ?? entityAttributes["unit_of_measurement"] as? String
        onUnit(resolvedUnit)
        onAttributes(entityAttributes.keys.sorted())
        // The value the decimals picker applies to: the chosen attribute, else the state.
        let raw = config.valueAttribute.flatMap { entityAttributes[$0] }.map { String(describing: $0) } ?? entityState
        onValueIsNumeric(Double(raw) != nil)
    }

    private func fetchEntityState() {
        lastFetchKey = fetchKey
        guard let entityId = config.entityId else {
            entityState = ""
            entityAttributes = [:]
            onUnit(nil)
            onAttributes([])
            return
        }
        isFetching = true
        Task {
            let result = await WatchComplicationLivePreview.fetchState(entityId: entityId, server: server)
            await MainActor.run {
                isFetching = false
                guard let result else { return }
                entityState = result.state
                entityAttributes = result.attributes
                reportDerived()
            }
        }
    }
}

#if DEBUG
#Preview {
    ScrollView {
        VStack(spacing: DesignSystem.Spaces.three) {
            AllFamiliesComplicationPreview(
                config: WatchComplicationConfig(serverId: "preview"),
                server: ServerFixture.standard,
                selectedFamily: .circular
            )

            AllFamiliesComplicationPreview(
                config: {
                    var config = WatchComplicationConfig(
                        serverId: "preview",
                        name: "Solar",
                        iconName: "solar-power",
                        iconColor: "#FFD60AFF"
                    )
                    config.setOptions(
                        WatchComplicationConfig.FamilyOptions(
                            showIcon: true,
                            showMin: false,
                            showMax: false,
                            tint: "#FFD60AFF",
                            gaugeStyle: WatchComplicationConfig.GaugeStyle.capacity.rawValue
                        ),
                        for: .circular
                    )
                    config.setOptions(
                        WatchComplicationConfig.FamilyOptions(tint: "#FFD60AFF"),
                        for: .corner
                    )
                    return config
                }(),
                server: ServerFixture.standard,
                selectedFamily: .corner
            )

            AllFamiliesComplicationPreview(
                config: {
                    var config = WatchComplicationConfig(
                        serverId: "preview",
                        name: "Humidity",
                        iconName: "water-percent",
                        iconColor: "#64D2FFFF"
                    )
                    for family in WatchComplicationConfig.Family.allCases {
                        config.setOptions(
                            WatchComplicationConfig.FamilyOptions(showGauge: false, tint: "#64D2FFFF"),
                            for: family
                        )
                    }
                    return config
                }(),
                server: ServerFixture.standard,
                selectedFamily: .rectangular
            )
        }
        .padding()
    }
}

#Preview("Floating (single family)") {
    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: DesignSystem.Spaces.three) {
        ForEach(WatchComplicationConfig.Family.allCases) { family in
            AllFamiliesComplicationPreview(
                config: WatchComplicationConfig(serverId: "preview", name: "Solar"),
                server: ServerFixture.standard,
                selectedFamily: family,
                showsOnlySelectedFamily: true
            )
        }
    }
    .padding()
}
#endif
#endif
