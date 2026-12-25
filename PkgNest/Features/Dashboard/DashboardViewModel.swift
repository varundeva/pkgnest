//
//  DashboardViewModel.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation
import Observation

@MainActor @Observable
final class DashboardViewModel {
    private(set) var summaries: [VersionSummary] = []
    private(set) var isLoading = false
    private let service: any PackageManaging

    init(service: any PackageManaging) {
        self.service = service
    }

    var totalPackages: Int { summaries.reduce(0) { $0 + $1.total } }
    var totalOutdated: Int { summaries.reduce(0) { $0 + ($1.outdated ?? 0) } }

    func load(_ versions: [NodeVersion]) async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        summaries = versions.map { VersionSummary(version: $0) }

        for index in summaries.indices {
            let version = summaries[index].version
            do {
                let packages = try await service.packages(for: version)
                summaries[index].total = packages.count
                let latest = try await service.latestVersions(for: version)
                summaries[index].outdated = packages.filter { latest[$0.name] != nil }.count
            } catch {
                summaries[index].errorMessage = error.localizedDescription
            }
        }
    }
}
