//
//  CommandResult.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation

nonisolated struct CommandResult: Sendable {
    let output: Data
    let errorText: String
    let exitCode: Int32
}
