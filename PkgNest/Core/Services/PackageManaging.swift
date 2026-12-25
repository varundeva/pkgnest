//
//  PackageManaging.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

nonisolated protocol PackageManaging: Sendable {
    @concurrent func packages(for version: NodeVersion) async throws -> [Package]
    @concurrent func latestVersions(for version: NodeVersion) async throws -> [String: String]
    @concurrent func update(_ name: String, for version: NodeVersion) async throws -> String
    @concurrent func remove(_ name: String, for version: NodeVersion) async throws -> String
}
