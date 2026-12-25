//
//  VersionsView.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import SwiftUI

struct VersionsView: View {
    @Bindable var model: VersionsViewModel

    var body: some View {
        List(model.versions, selection: $model.selectedID) { version in
            Text(version.name)
        }
        .overlay {
            if let message = model.errorMessage {
                Text(message).padding()
            }
        }
        .task { model.load() }
    }
}
