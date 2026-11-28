import Foundation

enum AppLanguage: String, CaseIterable, Identifiable {
    case zhHans = "zh-Hans"
    case en

    static let preferenceKey = "clashbar.ui.language"

    /// The interface language for this launch. It is fixed at startup, like any app that follows
    /// the system convention; changing the preference takes effect after the client relaunches.
    static let current: AppLanguage = {
        if let raw = UserDefaults.standard.string(forKey: preferenceKey),
           let stored = AppLanguage(rawValue: raw)
        {
            return stored
        }
        // No explicit choice yet: follow the system (and per-app) language order.
        let supported = AppLanguage.allCases.map(\.rawValue)
        let preferred = Bundle.preferredLocalizations(from: supported, forPreferences: Locale.preferredLanguages)
        return preferred.lazy.compactMap(AppLanguage.init(rawValue:)).first ?? .zhHans
    }()

    var id: String {
        rawValue
    }

    var localeIdentifier: String {
        switch self {
        case .zhHans:
            "zh_Hans_CN"
        case .en:
            "en_US_POSIX"
        }
    }
}

enum L10n {
    static func t(_ key: String, _ args: CVarArg...) -> String {
        self.t(key, args: args)
    }

    static func t(_ key: String, args: [CVarArg]) -> String {
        let format = self.localizedString(for: key)
        guard !args.isEmpty else { return format }
        return String(format: format, locale: self.locale, arguments: args)
    }

    private static let locale = Locale(identifier: AppLanguage.current.localeIdentifier)

    /// String tables for the launch language, then the development language as fallback. Located
    /// once; `Bundle` caches the loaded tables, so a lookup is a dictionary hit.
    private nonisolated(unsafe) static let stringBundles: [Bundle] = {
        var languages = [AppLanguage.current]
        if AppLanguage.current != .zhHans {
            languages.append(.zhHans)
        }
        let resourceBundles = AppResourceBundleLocator.candidateBundles()
        return languages.flatMap { language in
            resourceBundles.compactMap { L10n.localizationBundle(in: $0, language: language) }
        }
    }()

    /// Sentinel that no real translation equals, to tell "missing" from "translated as the key".
    private static let missingValue = "\u{0}"

    private static func localizedString(for key: String) -> String {
        for bundle in self.stringBundles {
            let value = bundle.localizedString(forKey: key, value: self.missingValue, table: nil)
            if value != self.missingValue {
                return value
            }
        }
        return key
    }

    private static func localizationBundle(in bundle: Bundle, language: AppLanguage) -> Bundle? {
        let candidateLocalizationNames = self.localizationNames(in: bundle, for: language)
        let candidatePaths: [String?] = candidateLocalizationNames.flatMap { localizationName in
            [
                bundle.path(forResource: localizationName, ofType: "lproj"),
                bundle.path(forResource: localizationName, ofType: "lproj", inDirectory: "Localization"),
                bundle.resourceURL?
                    .appendingPathComponent("Localization", isDirectory: true)
                    .appendingPathComponent("\(localizationName).lproj", isDirectory: true)
                    .path,
            ]
        }

        for path in candidatePaths.compactMap(\.self) {
            if let localizedBundle = Bundle(path: path) {
                return localizedBundle
            }
        }

        return nil
    }

    private static func localizationNames(in bundle: Bundle, for language: AppLanguage) -> [String] {
        let requestedName = language.rawValue
        let normalizedRequestedName = self.normalizedLocalizationName(requestedName)

        var names: [String] = [requestedName]
        for localization in bundle.localizations where
            self.normalizedLocalizationName(localization) == normalizedRequestedName
        {
            names.append(localization)
        }

        var seen = Set<String>()
        return names.filter { seen.insert($0).inserted }
    }

    private static func normalizedLocalizationName(_ name: String) -> String {
        name
            .replacingOccurrences(of: "_", with: "-")
            .lowercased()
    }
}
