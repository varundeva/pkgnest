//
//  NvmProvider.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation

nonisolated struct NvmProvider: NodeVersionProviding {
    var root = FileManager.default.homeDirectoryForCurrentUser
        .appending(path: ".nvm/versions/node")

    func versions() throws -> [NodeVersion] {
        try FileManager.default
            .contentsOfDirectory(at: root, includingPropertiesForKeys: nil,
                                 options: .skipsHiddenFiles)
            .map { NodeVersion(name: $0.lastPathComponent,
                               binURL: $0.appending(path: "bin")) }
            .sorted { $0.name.compare($1.name, options: .numeric) == .orderedDescending }
    }
}
