//
//  VersionSummary.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

struct VersionSummary: Identifiable {
    let version: NodeVersion
    var total = 0
    var outdated: Int?
    var errorMessage: String?
    var id: NodeVersion.ID { version.id }
}
