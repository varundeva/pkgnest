//
//  CommandRunner.swift
//  PkgNest
//
//  Created by Varun Deva on 25/12/26.
//

import Foundation

nonisolated struct CommandRunner: CommandRunning {
    @concurrent func run(_ tool: URL, _ args: [String]) async throws -> CommandResult {
        let process = Process()
        process.executableURL = tool
        process.arguments = args

        var env = ProcessInfo.processInfo.environment
        env["PATH"] = tool.deletingLastPathComponent().path + ":/usr/bin:/bin"
        process.environment = env

        // stderr goes to file, so full pipe cannot freeze app
        let errorURL = FileManager.default.temporaryDirectory
            .appending(path: UUID().uuidString)
        _ = FileManager.default.createFile(atPath: errorURL.path, contents: nil)
        defer { try? FileManager.default.removeItem(at: errorURL) }

        let outPipe = Pipe()
        process.standardOutput = outPipe
        process.standardError = try FileHandle(forWritingTo: errorURL)

        try process.run()
        let output = outPipe.fileHandleForReading.readDataToEndOfFile()
        process.waitUntilExit()

        return CommandResult(
            output: output,
            errorText: (try? String(contentsOf: errorURL, encoding: .utf8)) ?? "",
            exitCode: process.terminationStatus
        )
    }
}
