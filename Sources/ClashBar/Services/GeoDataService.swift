import Foundation

enum GeoDataAsset: String, CaseIterable, Sendable {
    case geoipMetadb = "geoip.metadb"
    case geositeDat = "GeoSite.dat"
    case geoipDat = "GeoIP.dat"
    case countryMMDB = "Country.mmdb"
    case asnMMDB = "ASN.mmdb"

    var fileName: String {
        self.rawValue
    }

    var remoteFileName: String {
        switch self {
        case .geoipMetadb:
            "geoip.metadb"
        case .geositeDat:
            "geosite.dat"
        case .geoipDat:
            "geoip.dat"
        case .countryMMDB:
            "country.mmdb"
        case .asnMMDB:
            "GeoLite2-ASN.mmdb"
        }
    }

    var minimumValidBytes: Int64 {
        switch self {
        case .geoipMetadb, .countryMMDB, .asnMMDB:
            512 * 1024
        case .geositeDat, .geoipDat:
            256 * 1024
        }
    }

    var candidateURLs: [URL] {
        let bases = [
            "https://testingcf.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/",
            "https://fastly.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/",
            "https://gcore.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/",
            "https://cdn.jsdelivr.net/gh/MetaCubeX/meta-rules-dat@release/",
            "https://github.com/MetaCubeX/meta-rules-dat/releases/download/latest/",
        ]
        return bases.compactMap { URL(string: $0 + self.remoteFileName) }
    }
}

enum GeoDataService {
    private static let session: URLSession = {
        let config = URLSessionConfiguration.ephemeral
        config.timeoutIntervalForRequest = 12
        config.timeoutIntervalForResource = 35
        config.waitsForConnectivity = false
        return URLSession(configuration: config)
    }()

    static func resolveWorkingDirectoryURL(configPath: String) -> URL {
        let configDirectoryURL = URL(fileURLWithPath: configPath)
            .standardizedFileURL
            .deletingLastPathComponent()
            .resolvingSymlinksInPath()
        if configDirectoryURL.lastPathComponent == "config" {
            return configDirectoryURL.deletingLastPathComponent()
        }
        return configDirectoryURL
    }

    static func requiredAssetsForPreflight(
        configPath: String,
        workingDirectoryURL: URL,
        fileManager: FileManager = .default) -> [GeoDataAsset]
    {
        let content = (try? String(contentsOfFile: configPath, encoding: .utf8)) ?? ""
        let lower = content.lowercased()

        var needed: [GeoDataAsset] = []
        let hasValidMetadb = self.hasValidAsset(.geoipMetadb, in: workingDirectoryURL, fileManager: fileManager)
        let hasValidCountry = self.hasValidAsset(.countryMMDB, in: workingDirectoryURL, fileManager: fileManager)
        let usesGeoDataMode = lower.contains("geodata-mode: true") || lower.contains("geodata-mode:true")

        if !hasValidMetadb && !hasValidCountry {
            needed.append(.geoipMetadb)
        }

        if usesGeoDataMode || lower.contains("geosite,") {
            if !self.hasValidAsset(.geositeDat, in: workingDirectoryURL, fileManager: fileManager) {
                needed.append(.geositeDat)
            }
        }

        if usesGeoDataMode {
            if !self.hasValidAsset(.geoipDat, in: workingDirectoryURL, fileManager: fileManager) {
                needed.append(.geoipDat)
            }
        }

        if lower.contains("geoip,asn") || lower.contains("asn.mmdb") || lower.contains("geolite2-asn") {
            if !self.hasValidAsset(.asnMMDB, in: workingDirectoryURL, fileManager: fileManager) {
                needed.append(.asnMMDB)
            }
        }

        return needed
    }

    static func inferredMissingAssets(
        fromValidationDetails details: String,
        workingDirectoryURL: URL,
        fileManager: FileManager = .default) -> [GeoDataAsset]
    {
        let lower = details.lowercased()
        var assets: [GeoDataAsset] = []

        if lower.contains("country.mmdb") {
            assets.append(.countryMMDB)
        }
        if lower.contains("geoip.metadb") || lower.contains("mmdb") {
            assets.append(.geoipMetadb)
        }
        if lower.contains("geosite") {
            assets.append(.geositeDat)
        }
        if lower.contains("geoip.dat") || lower.contains("geodata") {
            assets.append(.geoipDat)
        }
        if lower.contains("asn") {
            assets.append(.asnMMDB)
        }

        if assets.isEmpty {
            assets = [.geoipMetadb, .geositeDat]
        }

        var deduplicated: [GeoDataAsset] = []
        for asset in assets where !deduplicated.contains(asset) {
            if !self.hasValidAsset(asset, in: workingDirectoryURL, fileManager: fileManager) {
                deduplicated.append(asset)
            }
        }
        return deduplicated
    }

    static func hasValidAsset(
        _ asset: GeoDataAsset,
        in workingDirectoryURL: URL,
        fileManager: FileManager = .default) -> Bool
    {
        let targetURL = workingDirectoryURL.appendingPathComponent(asset.fileName, isDirectory: false)
        guard fileManager.fileExists(atPath: targetURL.path),
              let attributes = try? fileManager.attributesOfItem(atPath: targetURL.path),
              let fileSize = attributes[.size] as? NSNumber
        else {
            return false
        }
        return fileSize.int64Value >= asset.minimumValidBytes
    }

    static func downloadAsset(
        _ asset: GeoDataAsset,
        to workingDirectoryURL: URL,
        fileManager: FileManager = .default) async -> URL?
    {
        let targetURL = workingDirectoryURL.appendingPathComponent(asset.fileName, isDirectory: false)
        let temporaryURL = workingDirectoryURL.appendingPathComponent(
            ".\(asset.fileName).\(UUID().uuidString).tmp",
            isDirectory: false)

        defer {
            try? fileManager.removeItem(at: temporaryURL)
        }

        for url in asset.candidateURLs {
            var request = URLRequest(url: url)
            request.timeoutInterval = 12
            request.cachePolicy = .reloadIgnoringLocalCacheData
            request.setValue("MihoBar", forHTTPHeaderField: "User-Agent")

            do {
                let (downloadedURL, response) = try await self.session.download(for: request)
                defer {
                    try? fileManager.removeItem(at: downloadedURL)
                }

                guard let httpResponse = response as? HTTPURLResponse,
                      (200..<300).contains(httpResponse.statusCode)
                else {
                    continue
                }

                guard let attributes = try? fileManager.attributesOfItem(atPath: downloadedURL.path),
                      let fileSize = attributes[.size] as? NSNumber,
                      fileSize.int64Value >= asset.minimumValidBytes
                else {
                    continue
                }

                try? fileManager.removeItem(at: temporaryURL)
                try fileManager.copyItem(at: downloadedURL, to: temporaryURL)
                if fileManager.fileExists(atPath: targetURL.path) {
                    try fileManager.removeItem(at: targetURL)
                }
                try fileManager.moveItem(at: temporaryURL, to: targetURL)
                return url
            } catch {
                continue
            }
        }

        return nil
    }
}
