//
//  NodeVersionProviding.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

nonisolated protocol NodeVersionProviding: Sendable {
    func versions() throws -> [NodeVersion]
}
