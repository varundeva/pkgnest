//
//  DashboardView.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import SwiftUI

struct DashboardView: View {
    let model: DashboardViewModel
    let versions: [NodeVersion]
    let open: (NodeVersion) -> Void

    var body: some View {
        Form {
            Section("Overview") {
                LabeledContent("Node versions", value: "\(versions.count)")
                LabeledContent("Global packages", value: "\(model.totalPackages)")
                LabeledContent("Updates available", value: "\(model.totalOutdated)")
            }
            Section("Versions") {
                ForEach(model.summaries) { summary in
                    HStack {
                        VStack(alignment: .leading) {
                            Text(summary.version.name).font(.headline)
                            Text(status(summary)).foregroundStyle(.secondary).lineLimit(2)
                        }
                        Spacer()
                        Button("Open") { open(summary.version) }
                    }
                }
            }
        }
        .formStyle(.grouped)
        .toolbar {
            if model.isLoading { ProgressView().controlSize(.small) }
        }
        .task(id: versions) { await model.load(versions) }
    }

    private func status(_ summary: VersionSummary) -> String {
        if let error = summary.errorMessage { return error }
        guard let outdated = summary.outdated else { return "Checking…" }
        return "\(summary.total) packages, \(outdated) updates"
    }
}
