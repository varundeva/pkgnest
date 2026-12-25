//
//  LogsView.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import SwiftUI

struct LogsView: View {
    let model: LogsViewModel

    var body: some View {
        ScrollView {
            Text(model.text)
                .font(.system(.caption, design: .monospaced))
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(8)
        }
        .defaultScrollAnchor(.bottom)
        .safeAreaInset(edge: .top) {
            HStack {
                Text("Log").font(.headline)
                Spacer()
                Button("Clear", systemImage: "xmark.circle") { model.clear() }
                    .disabled(model.text.isEmpty)
            }
            .padding(6)
            .background(.bar)
        }
    }
}
