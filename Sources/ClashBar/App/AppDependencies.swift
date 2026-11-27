import Foundation

@MainActor
struct AppDependencies {
    let processManager: any MihomoControlling
    let configService: ConfigService
    let systemProxyService: SystemProxyService
    let tunPermissionService: TunPermissionService
    let launchAtLoginService: AppLaunchService
    let workingDirectoryManager: WorkingDirectoryManager
    let networkReachabilityMonitor: NetworkReachabilityMonitor
    let ssidMonitorService: SSIDMonitorService
    let remoteMachineStore: RemoteMachineStore
    let proxyGroupIconCache: ProxyGroupIconCache
    let clashbarLogStore: AppLogStore
    let mihomoLogStore: AppLogStore

    static var live: AppDependencies {
        let workingDirectoryManager = WorkingDirectoryManager()
        let systemProxyService = SystemProxyService()
        let processManager = MihomoProcessManager(
            workingDirectoryManager: workingDirectoryManager,
            privilegedTerminationHandler: { binaryPath, preferredPid in
                systemProxyService.terminateCoreProcessesBlocking(
                    binaryPath: binaryPath,
                    preferredPid: preferredPid)
            })
        let configManager = ConfigDirectoryManager(workingDirectoryManager: workingDirectoryManager)
        let configService = ConfigService(
            configManager: configManager,
            configImportService: ConfigImportService())
        let sharedSession = URLSessionFactory.makeEphemeralSession(options: .init(
            timeoutIntervalForRequest: 15,
            timeoutIntervalForResource: 30,
            httpMaximumConnectionsPerHost: 4))
        let clashbarLogStore = AppLogStore(
            logFileURL: workingDirectoryManager.logsDirectoryURL.appendingPathComponent(
                "mihobar.log",
                isDirectory: false))
        let mihomoLogStore = AppLogStore(
            logFileURL: workingDirectoryManager.logsDirectoryURL.appendingPathComponent(
                "mihomo.log",
                isDirectory: false))

        return AppDependencies(
            processManager: processManager,
            configService: configService,
            systemProxyService: systemProxyService,
            tunPermissionService: TunPermissionService(),
            launchAtLoginService: AppLaunchService(),
            workingDirectoryManager: workingDirectoryManager,
            networkReachabilityMonitor: NetworkReachabilityMonitor(),
            ssidMonitorService: SSIDMonitorService(),
            remoteMachineStore: RemoteMachineStore(session: sharedSession),
            proxyGroupIconCache: ProxyGroupIconCache(
                iconDirectory: workingDirectoryManager.iconDirectoryURL,
                session: sharedSession),
            clashbarLogStore: clashbarLogStore,
            mihomoLogStore: mihomoLogStore)
    }
}
