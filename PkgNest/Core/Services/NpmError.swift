//
//  NpmError.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation

nonisolated struct NpmError: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}
