//
//  Package.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation

nonisolated struct Package: Identifiable, Hashable, Sendable {
    let name: String
    let installed: String
    var latest: String?
    var id: String { name }
}
