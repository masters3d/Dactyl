import DactylCC
import DactylCLI
import Foundation
import XCTest

/// End-to-end runs of the `dactyl` commands (only the fast test keys variant writes files).
final class CommandTests: XCTestCase {
    func testHelp() {
        let result = runDactyl("help")
        XCTAssertEqual(result.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(result.output, DactylCLI.usage)
        XCTAssertEqual(result.error, "")
    }

    func testListPrintsTheFileNamesInWriteOrder() {
        let result = runDactyl("list", "--no-intermediate")
        XCTAssertEqual(result.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(
            result.output,
            "product_left.scad\nproduct_right.scad\nproduct_left_bottom.scad\nproduct_right_bottom.scad\n"
        )
    }

    func testUsageErrorsExitWith64() {
        let result = runDactyl("generate", "--bogus")
        XCTAssertEqual(result.exitCode, DactylCLI.ExitCode.usage)
        XCTAssertEqual(result.output, "")
        XCTAssertEqual(result.error, "error: unknown option '--bogus'\nRun 'dactyl help' for usage.\n")
    }

    func testCheckAndLayouts() {
        let checked = runDactyl("check", "--bowl", "level-pinky", "--thumb-cluster", "five-keys")
        XCTAssertEqual(checked.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(checked.output, "ok: the layout makes a case without problems\n")
        XCTAssertEqual(checked.error, "")

        let listed = runDactyl("layouts")
        XCTAssertEqual(listed.exitCode, DactylCLI.ExitCode.success)
        for name in BowlLayout.presets.map(\.name) + ThumbClusterLayout.presets.map(\.name) {
            XCTAssertTrue(listed.output.contains("\n  \(name) "), name)
        }
    }

    func testGenerateWritesArtifactsAndVerifyChecksThem() throws {
        let directory = try TemporaryDirectory()
        let scadFile = ArtifactName.testKeys + ".scad"

        let generated = runDactyl("generate", "--test-keys", "-o", directory.path)
        XCTAssertEqual(generated.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(generated.error, "")

        try FileSystem.writeFile(Array(generated.output.utf8), to: directory.file(ArtifactVerification.logFileName))
        let verified = runDactyl("verify", directory.path, "--test-keys")
        XCTAssertEqual(verified.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(
            verified.output,
            """
            ok        \(scadFile)
            ok        log (\(directory.file(ArtifactVerification.logFileName)))
            2 of 2 files match \(directory.path)

            """
        )

        // verify reports the first line that differs.
        let original = String(decoding: try FileSystem.readFile(directory.file(scadFile)), as: UTF8.self)
        var lines = original.split(separator: "\n", omittingEmptySubsequences: false)
        let originalLine = lines[1]
        lines[1] = "  changed"
        try FileSystem.writeFile(Array(lines.joined(separator: "\n").utf8), to: directory.file(scadFile))
        let changed = runDactyl("verify", "--quiet", directory.path, "--test-keys")
        XCTAssertEqual(changed.exitCode, DactylCLI.ExitCode.failure)
        XCTAssertEqual(
            changed.output,
            """
            DIFFERENT \(scadFile) at line 2
              expected:   changed
              actual:   \(originalLine)
            1 of 2 files don't match \(directory.path)

            """
        )

        try FileManager.default.removeItem(atPath: directory.file(scadFile))
        let missing = runDactyl("verify", "-q", directory.path, "--test-keys")
        XCTAssertEqual(missing.exitCode, DactylCLI.ExitCode.failure)
        XCTAssertTrue(
            missing.output.hasPrefix("MISSING   \(scadFile): cannot open \(directory.file(scadFile)): "),
            missing.output
        )
    }

    func testGenerateOnlyWritesTheSelectedFiles() throws {
        let directory = try TemporaryDirectory()
        let fileName = "product_right_bottom.scad"
        let result = runDactyl("generate", "-q", "--no-intermediate", "--only", fileName, "-o", directory.path)
        XCTAssertEqual(result.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(result.output, "")

        XCTAssertFalse(FileSystem.isFile(directory.file("product_left.scad")))
        XCTAssertTrue(FileSystem.isFile(directory.file(fileName)))
    }

    func testDigestPrintsAndChecksManifests() throws {
        let directory = try TemporaryDirectory()
        let printed = runDactyl("digest", "--test-keys")
        XCTAssertEqual(printed.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(printed.error, "")
        let manifestPath = directory.file("expected.sha256")
        try FileSystem.writeFile(Array(printed.output.utf8), to: manifestPath)

        let checked = runDactyl("digest", "--test-keys", "--check", manifestPath)
        XCTAssertEqual(checked.exitCode, DactylCLI.ExitCode.success)
        XCTAssertEqual(checked.output, "2 of 2 digests match \(manifestPath)\n")

        let mismatched = runDactyl("digest", "--test-keys", "--caps", "--check", manifestPath)
        XCTAssertEqual(mismatched.exitCode, DactylCLI.ExitCode.failure)
        XCTAssertTrue(mismatched.output.contains("\(ArtifactName.testKeys).scad: digest"))
        XCTAssertTrue(mismatched.output.contains("1 problem checking \(manifestPath)"))
    }
}
