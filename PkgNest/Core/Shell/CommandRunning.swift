//
//  CommandRunning.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation

nonisolated protocol CommandRunning: Sendable {
    @concurrent func run(_ tool: URL, _ args: [String]) async throws -> CommandResult
}
