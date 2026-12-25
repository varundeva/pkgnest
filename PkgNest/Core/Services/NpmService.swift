//
//  NpmService.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation

nonisolated struct NpmService: PackageManaging {
    let runner: any CommandRunning

    private struct ListResponse: Decodable {
        struct Item: Decodable { let version: String? }
        let dependencies: [String: Item]?
    }

    private struct OutdatedItem: Decodable { let latest: String? }

    @concurrent func packages(for version: NodeVersion) async throws -> [Package] {
        let data = try await npm(["ls", "-g", "--depth=0", "--json"], version)
        let response = try JSONDecoder().decode(ListResponse.self, from: data)
        return (response.dependencies ?? [:])
            .map { Package(name: $0.key, installed: $0.value.version ?? "?") }
            .sorted { $0.name < $1.name }
    }

    @concurrent func latestVersions(for version: NodeVersion) async throws -> [String: String] {
        let data = try await npm(["outdated", "-g", "--json"], version, allowed: [0, 1])
        if data.isEmpty { return [:] }
        let items = try JSONDecoder().decode([String: OutdatedItem].self, from: data)
        // exit 1 also means real failure
        if items["error"] != nil { throw NpmError(message: "npm outdated failed") }
        return items.compactMapValues(\.latest)
    }

    @concurrent func update(_ name: String, for version: NodeVersion) async throws -> String {
        let data = try await npm(["install", "-g", "\(name)@latest"], version)
        return String(decoding: data, as: UTF8.self)
    }

    @concurrent func remove(_ name: String, for version: NodeVersion) async throws -> String {
        let data = try await npm(["uninstall", "-g", name], version)
        return String(decoding: data, as: UTF8.self)
    }
    
    private func npm(_ args: [String], _ version: NodeVersion,
                     allowed: Set<Int32> = [0]) async throws -> Data {
        let tool = version.binURL.appending(path: "npm")
        let result = try await runner.run(tool, args)
        guard allowed.contains(result.exitCode) else {
            throw NpmError(message: result.errorText)
        }
        return result.output
    }
    
}
