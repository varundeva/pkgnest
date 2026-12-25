//
//  PackagesViewModel.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation
import Observation

@MainActor @Observable
final class PackagesViewModel {
    private(set) var packages: [Package] = []
    private(set) var isLoading = false
    private(set) var checkedUpdates = false
    private(set) var errorMessage: String?

    private(set) var isBusy = false
    private let service: any PackageManaging
    private let log: (String) -> Void
    private var requestID = UUID()
    private var currentVersion: NodeVersion?

    init(service: any PackageManaging, log: @escaping (String) -> Void) {
        self.service = service
        self.log = log
    }

    func load(_ version: NodeVersion) async {
        currentVersion = version
        let id = UUID()
        requestID = id
        packages = []
        errorMessage = nil
        checkedUpdates = false
        isLoading = true

        do {
            var list = try await service.packages(for: version)
            guard id == requestID else { return }  // user switched version
            packages = list

            let latest = try await service.latestVersions(for: version)
            guard id == requestID else { return }
            for index in list.indices {
                list[index].latest = latest[list[index].name]
            }
            packages = list
            checkedUpdates = true
        } catch {
            guard id == requestID else { return }
            errorMessage = error.localizedDescription
        }
        isLoading = false
    }
    
    func update(_ package: Package, in version: NodeVersion) async {
        await perform("[\(version.name)] update \(package.name)", version) {
            try await service.update(package.name, for: version)
        }
    }

    func remove(_ package: Package, in version: NodeVersion) async {
        await perform("[\(version.name)] remove \(package.name)", version) {
            try await service.remove(package.name, for: version)
        }
    }

    private func perform(_ title: String, _ version: NodeVersion,
                         action: () async throws -> String) async {
        guard !isBusy else { return }
        isBusy = true
        defer { isBusy = false }

        log("▶ " + title)
        do {
            log(try await action())
            log("✓ done")
        } catch {
            log("✗ " + error.localizedDescription)
        }
        if let current = currentVersion, current == version {
            await load(current)
        }
    }
    
    func updateAll(in version: NodeVersion) async {
        guard !isBusy, !isLoading else { return }
        isBusy = true
        defer { isBusy = false }

        for package in packages where package.latest != nil {
            log("▶ [\(version.name)] update \(package.name)")
            do {
                log(try await service.update(package.name, for: version))
                log("✓ done")
            } catch {
                log("✗ " + error.localizedDescription)
            }
        }
        if let current = currentVersion, current == version {
            await load(current)
        }
    }
    
    func copy(_ chosen: [String], from source: NodeVersion, to target: NodeVersion) async {
        guard !isBusy, !isLoading else { return }
        isBusy = true
        defer { isBusy = false }

        let names = chosen.filter { !["npm", "corepack"].contains($0) }
        log("▶ copy \(source.name) → \(target.name)")
        do {
            let existing = Set(try await service.packages(for: target).map(\.name))
            for name in names where !existing.contains(name) {
                log("▶ [\(target.name)] install \(name)")
                do {
                    log(try await service.update(name, for: target))
                } catch {
                    log("✗ " + error.localizedDescription)
                }
            }
            log("✓ copy finished")
        } catch {
            log("✗ " + error.localizedDescription)
        }
        if let current = currentVersion, current == target {
            await load(current)
        }
    }
}
