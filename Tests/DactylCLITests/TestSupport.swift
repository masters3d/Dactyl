import Foundation
import DactylCLI

/// What a `dactyl` invocation printed and returned.
struct CommandResult {
    var exitCode: Int32
    var output = ""
    var error = ""
}

func runDactyl(_ arguments: String...) -> CommandResult {
    var result = CommandResult(exitCode: -1)
    result.exitCode = DactylCLI.run(arguments, output: { result.output += $0 }, error: { result.error += $0 })
    return result
}

/// A new empty directory, deleted with its files when released.
final class TemporaryDirectory {
    let url: URL

    var path: String {
        url.path
    }

    init() throws {
        url = FileManager.default.temporaryDirectory
            .appendingPathComponent("dactyl-tests-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: false)
    }

    func file(_ name: String) -> String {
        url.appendingPathComponent(name).path
    }

    deinit {
        try? FileManager.default.removeItem(at: url)
    }
}
