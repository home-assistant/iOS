import Foundation

/// A port of `computeUpdateStateDisplay` from the frontend's `src/data/update.ts`.
public enum UpdateDisplay {
    /// Whether an entity supports a feature, the frontend's `supportsFeature`: a bit of its
    /// `supported_features`.
    public static func supportsFeature(_ attributes: [String: Any], _ feature: UpdateEntityFeature) -> Bool {
        let supported = JSValue(attributes[EntityAttributeName.supportedFeatures.rawValue]).number
        guard supported.isFinite else {
            return false
        }
        return Int(supported) & feature.rawValue != 0
    }

    /// Where an update entity is, in words.
    ///
    /// - When installing, and the entity does not report progress: "Installing".
    /// - When installing, and it reports progress but has none yet: "Preparing".
    /// - When installing with progress: "Installing (42%)".
    /// - When the latest version is skipped: the latest version.
    /// - Otherwise the state as any entity's: "Update available", "Up-to-date".
    ///
    /// - Parameters:
    ///   - stateObj: The update entity.
    ///   - localize: The translations.
    ///   - locale: The user's language and formatting, for the progress.
    ///   - formatEntityState: The state of the entity in words.
    ///   - host: The device.
    public static func computeUpdateStateDisplay(
        _ stateObj: DisplayEntity,
        _ localize: FrontendLocalization,
        _ locale: FrontendLocale,
        _ formatEntityState: (DisplayEntity) -> String,
        host: HostEnvironment = .current
    ) -> String {
        let attributes = stateObj.attributes
        func attribute(_ name: EntityAttributeName) -> JSValue {
            JSValue(attributes[name.rawValue])
        }

        // An install can be in progress even when the state is "off", e.g. when
        // downgrading firmware (installed_version is newer than latest_version).
        // Show the installing status regardless of state in that case.
        if attribute(.inProgress).isTruthy {
            guard supportsFeature(attributes, .progress) else {
                return localize.string(.updateInstalling)
            }
            // The install has not started yet, for example while a backup is
            // created before the update.
            let percentage = attribute(.updatePercentage)
            if percentage.isNullish {
                return localize.string(.updatePreparing)
            }
            // Without a display precision the frontend passes no fraction digits at all, and the
            // browser then writes up to three.
            var options = NumberFormatOptions(minimumFractionDigits: 0, maximumFractionDigits: 3)
            let precision = attribute(.displayPrecision)
            if case let .number(digits) = precision, JSNumber.isInteger(digits) {
                options = NumberFormatOptions(minimumFractionDigits: Int(digits), maximumFractionDigits: Int(digits))
            }
            let input: NumberInput
            if case let .string(string) = percentage {
                input = .string(string)
            } else {
                input = .number(percentage.number)
            }
            let progress = (try? NumberFormatting.formatNumber(input, locale, options, host: host)) ?? input.text
            return localize.string(.updateInstallingWithProgress)
                .replacingOccurrences(of: FrontendStringKey.progressPlaceholder, with: progress)
        }

        if stateObj.state == KnownEntityState.off.rawValue {
            let latestVersion = attribute(.latestVersion)
            if latestVersion.isTruthy, case let .string(latest) = latestVersion,
               case let .string(skipped) = attribute(.skippedVersion), skipped == latest {
                return latest
            }
        }

        return formatEntityState(stateObj)
    }
}
