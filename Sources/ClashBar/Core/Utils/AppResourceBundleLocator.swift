import Foundation

enum AppResourceBundleLocator {
    private static let candidateModuleBundleNames = [
        "MihoBar_MihoBar.bundle",
        "ClashBar_ClashBar.bundle",
    ]

    static func moduleBundle() -> Bundle? {
        for url in self.candidateModuleBundleURLs() {
            if let bundle = Bundle(url: url) {
                return bundle
            }
        }
        return nil
    }

    static func candidateBundles() -> [Bundle] {
        var bundles: [Bundle] = []
        if let module = moduleBundle() {
            bundles.append(module)
        }
        bundles.append(Bundle.main)
        return bundles
    }

    static func candidateResourceRoots() -> [URL] {
        var roots: [URL] = []
        if let module = moduleBundle(), let moduleRoot = module.resourceURL {
            roots.append(moduleRoot)
        }
        if let mainRoot = Bundle.main.resourceURL {
            roots.append(mainRoot)
        }
        return self.deduplicated(roots)
    }

    private static let candidateConfigTemplateRelativePaths = [
        "ConfigTemplates/MihoBar.yaml",
        "Resources/ConfigTemplates/MihoBar.yaml",
        "MihoBar.yaml",
        "ConfigTemplates/ClashBar.yaml",
        "Resources/ConfigTemplates/ClashBar.yaml",
        "ClashBar.yaml",
    ]

    static func bundledConfigTemplateURL(fileManager: FileManager = .default) -> URL? {
        for root in self.candidateResourceRoots() {
            for relativePath in self.candidateConfigTemplateRelativePaths {
                let candidate = root.appendingPathComponent(relativePath, isDirectory: false)
                if fileManager.fileExists(atPath: candidate.path) {
                    return candidate
                }
            }
        }
        return nil
    }

    private static func candidateModuleBundleURLs() -> [URL] {
        var urls: [URL] = []

        let appBundleURL = Bundle.main.bundleURL
        let appResourcesURL = Bundle.main.resourceURL
        let executableURL = URL(fileURLWithPath: CommandLine.arguments[0], isDirectory: false)
        let executableDirectoryURL = executableURL.deletingLastPathComponent()

        for bundleName in self.candidateModuleBundleNames {
            urls.append(appBundleURL.appendingPathComponent(bundleName, isDirectory: true))
            if let appResourcesURL {
                urls.append(appResourcesURL.appendingPathComponent(bundleName, isDirectory: true))
                urls.append(
                    appResourcesURL
                        .appendingPathComponent("Resources", isDirectory: true)
                        .appendingPathComponent(bundleName, isDirectory: true))
            }
            urls.append(executableDirectoryURL.appendingPathComponent(bundleName, isDirectory: true))
        }

        return self.deduplicated(urls)
    }

    private static func deduplicated(_ urls: [URL]) -> [URL] {
        var seen = Set<String>()
        var result: [URL] = []
        for url in urls {
            let key = url.standardizedFileURL.path
            if seen.insert(key).inserted {
                result.append(url)
            }
        }
        return result
    }
}
