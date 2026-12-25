//
//  NodeVersion.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation

nonisolated struct NodeVersion: Identifiable, Hashable, Sendable {
    let name: String
    let binURL: URL
    var id: URL { binURL }
}
