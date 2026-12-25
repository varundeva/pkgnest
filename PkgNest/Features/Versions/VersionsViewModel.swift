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
            selectedID = selectedID ?? versions.first?.id
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
