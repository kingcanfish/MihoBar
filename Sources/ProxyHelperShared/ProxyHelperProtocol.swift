import Foundation

public enum ProxyHelperConstants {
    public static let machServiceName = "com.mihobar.helper"
    public static let daemonPlistName = "com.mihobar.helper.plist"
    public static let helperBundleProgram = "Contents/Library/HelperTools/com.mihobar.helper"
    public static let helperBundlePlist = "Contents/Library/LaunchDaemons/com.mihobar.helper.plist"
    public static let installedHelperPath = "/Library/PrivilegedHelperTools/com.mihobar.helper"
    public static let installedPlistPath = "/Library/LaunchDaemons/com.mihobar.helper.plist"
    public static let installedVersionPath = "/Library/PrivilegedHelperTools/com.mihobar.helper.version"
    public static let helperVersion = 3
    public static let allowedClientBundleIdentifier = "com.mihobar"
    public static let allowedClientRequirement = "identifier \"\(allowedClientBundleIdentifier)\""
}

@objc(ProxyHelperProtocol)
public protocol ProxyHelperProtocol {
    func ping(completion: @escaping (Bool, String?) -> Void)
    func setSystemProxy(
        host: String,
        httpPort: Int,
        httpsPort: Int,
        socksPort: Int,
        completion: @escaping (Bool, String?) -> Void)
    func clearSystemProxy(completion: @escaping (Bool, String?) -> Void)
    func getSystemProxyState(completion: @escaping (Bool, Bool, String?) -> Void)
    func getSystemProxyActiveTarget(completion: @escaping (Bool, String?, Int, String?) -> Void)
    func isSystemProxyConfigured(
        host: String,
        httpPort: Int,
        httpsPort: Int,
        socksPort: Int,
        completion: @escaping (Bool, Bool, String?) -> Void)
    func getSystemProxyExceptions(completion: @escaping (Bool, String?, String?) -> Void)
    func setSystemProxyExceptions(serializedExceptions: String, completion: @escaping (Bool, String?) -> Void)
    func terminateCoreProcesses(
        binaryPath: String,
        preferredPid: Int32,
        completion: @escaping (Bool, String?) -> Void)
}
