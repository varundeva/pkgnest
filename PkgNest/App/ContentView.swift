//
//  ContentView.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//
import SwiftUI

struct ContentView: View {
    let versionsModel: VersionsViewModel
    let packagesModel: PackagesViewModel
    let logsModel: LogsViewModel
    let dashboardModel: DashboardViewModel
    
    var body: some View {
        NavigationSplitView {
            VersionsView(model: versionsModel)
        } detail: {
            if let version = versionsModel.versions.first(where: { $0.id == versionsModel.selectedID }) {
                VSplitView {
                 PackagesView(model: packagesModel, version: version,
                                                      allVersions: versionsModel.versions)
                        .frame(minHeight: 200)
                    LogsView(model: logsModel)
                        .frame(minHeight: 100)
                }
            } else {
                DashboardView(model: dashboardModel, versions: versionsModel.versions) {
                    versionsModel.selectedID = $0.id
                }
            }
        }
    }
}
