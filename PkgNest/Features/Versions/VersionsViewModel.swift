//
//  VersionsViewModel.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation
import Observation

@MainActor @Observable
final class VersionsViewModel {
    static let overviewID = URL(filePath: "/overview")
    
    private(set) var versions: [NodeVersion] = []
    private(set) var errorMessage: String?
    var selectedID: NodeVersion.ID?

    private let provider: any NodeVersionProviding

    init(provider: any NodeVersionProviding) {
        self.provider = provider
    }

    func load() {
        do {
            versions = try provider.versions()
            selectedID = selectedID ?? Self.overviewID
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
