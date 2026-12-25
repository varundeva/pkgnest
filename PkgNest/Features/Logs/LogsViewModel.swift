//
//  LogsViewModel.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Observation

@MainActor @Observable
final class LogsViewModel {
    private(set) var text = ""
    func clear() {
        text = ""
    }
    func add(_ line: String) {
        text += line + "\n"
    }
}
