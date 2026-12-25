import SwiftUI

@main
struct PkgNestApp: App {
    @State private var versionsModel = VersionsViewModel(provider: NvmProvider())
    @State private var packagesModel: PackagesViewModel
    @State private var logsModel: LogsViewModel

    init() {
        let logs = LogsViewModel()
        _logsModel = State(initialValue: logs)
        _packagesModel = State(initialValue: PackagesViewModel(
            service: NpmService(runner: CommandRunner()),
            log: { logs.add($0) }))
    }

    var body: some Scene {
        WindowGroup {
            ContentView(versionsModel: versionsModel,
                                    packagesModel: packagesModel,
                                    logsModel: logsModel)
        }
    }
}
