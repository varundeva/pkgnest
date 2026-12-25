//
//  PackagesView.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import SwiftUI

struct PackagesView: View {
    let model: PackagesViewModel
    let version: NodeVersion
    let allVersions: [NodeVersion]
    
    @State private var selection = Set<Package.ID>()
    @State private var copyTarget: NodeVersion?
    @State private var pendingRemoval: [Package] = []
    @State private var query = ""
    @State private var confirmUpdateAll = false


    private var outdatedCount: Int {
        model.packages.filter { $0.latest != nil }.count
    }
    
    private var filtered: [Package] {
        query.isEmpty
            ? model.packages
            : model.packages.filter { $0.name.localizedStandardContains(query) }
    }
    
    private var selected: [Package] {
          filtered.filter { selection.contains($0.id) }
      }
    
    private var copyNames: [String] {
           (selected.isEmpty ? model.packages : selected)
               .map(\.name)
               .filter { !["npm", "corepack"].contains($0) }
       }
    
    private var copyLabel: String {
        if copyNames.isEmpty {
            return selected.isEmpty ? "Nothing to copy" : "npm/corepack can't be copied"
        }
        return selected.isEmpty
            ? "Copy All (\(copyNames.count)) to…"
            : "Copy Selected (\(copyNames.count)) to…"
    }
    
    var body: some View {
        Table(filtered, selection: $selection) {
            TableColumn("Package", value: \.name)
            TableColumn("Installed", value: \.installed)
            TableColumn("Latest") { package in
                Text(package.latest ?? (model.checkedUpdates ? "Up to date" : "—"))
            }
        }
        .safeAreaInset(edge: .bottom) {
            if let message = model.errorMessage {
                Text(message).foregroundStyle(.red).lineLimit(4).padding()
            }
        }
        .toolbar {
            Button("Update", systemImage: "arrow.up.circle") {
                let chosen = selected.filter { $0.latest != nil }
                Task {
                    for package in chosen { await model.update(package, in: version) }
                }
            }
            .disabled(!selected.contains { $0.latest != nil }
                      || model.isBusy || model.isLoading)

            Button("Remove", systemImage: "trash") {
                pendingRemoval = selected.filter { !["npm", "corepack"].contains($0.name) }
            }
            .disabled(!selected.contains { !["npm", "corepack"].contains($0.name) }
                      || model.isBusy || model.isLoading)
        }
        .confirmationDialog("Remove \(pendingRemoval.count) package(s)?",
                            isPresented: Binding(get: { !pendingRemoval.isEmpty },
                                                 set: { if !$0 { pendingRemoval = [] } })) {
            Button("Remove", role: .destructive) {
                let chosen = pendingRemoval
                Task {
                    for package in chosen { await model.remove(package, in: version) }
                }
            }
        } message: {
            Text(pendingRemoval.map(\.name).joined(separator: ", "))
        }
        .confirmationDialog("Copy \(copyNames.count) package(s)?",
                            isPresented: Binding(get: { copyTarget != nil },
                                                 set: { if !$0 { copyTarget = nil } }),
                            presenting: copyTarget) { target in
            Button("Copy to \(target.name)") {
                let names = copyNames
                Task { await model.copy(names, from: version, to: target) }
            }
        } message: { target in
            Text("Installs latest of: \(copyNames.joined(separator: ", ")) on \(target.name). Already installed ones are skipped.")
        }
        .onChange(of: version.id) { selection = [] }
        .task(id: version.id) { await model.load(version) }
        .searchable(text: $query, prompt: "Search packages")
        .confirmationDialog("Update \(outdatedCount) packages?",
                            isPresented: $confirmUpdateAll) {
            Button("Update All") {
                Task { await model.updateAll(in: version) }
            }
        } message: {
            Text("Installs latest versions on Node \(version.name). Major updates may break things.")
        }
        .safeAreaInset(edge: .top) {
            HStack {
                Text("Packages").font(.headline)
                Spacer()
                Button("Reload", systemImage: "arrow.clockwise") {
                    Task { await model.load(version) }
                }
                Button("Update All (\(outdatedCount))") { confirmUpdateAll = true }
                    .disabled(outdatedCount == 0 || model.isBusy || model.isLoading)
                .keyboardShortcut("r")
                .disabled(model.isLoading || model.isBusy)
                Menu(copyLabel) {
                    ForEach(allVersions.filter { $0.id != version.id }) { target in
                        Button(target.name) { copyTarget = target }
                    }
                }
                .fixedSize()
                .help("⌘-click rows to select several. No selection copies all.")
                .disabled(allVersions.count < 2 || copyNames.isEmpty
                          || model.isBusy || model.isLoading)
                
            }
            .padding(6)
            .background(.bar)
        }
        
    }
}
