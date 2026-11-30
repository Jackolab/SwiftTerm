#if os(macOS)
import Foundation
import Testing

@testable import SwiftTerm

struct MetalLibraryLookupTests {
    /// An app ships the shader library in its own SwiftTerm resource bundle;
    /// the lookup must find it there without listing every loaded bundle and
    /// framework, which costs over a second on a cold iOS launch.
    @Test func aMetallibInTheAppsOwnBundleSkipsTheFullBundleScan() throws {
        let app = FileManager.default.temporaryDirectory
            .appendingPathComponent("lookup-\(UUID().uuidString).app")
        defer { try? FileManager.default.removeItem(at: app) }
        let resources = app.appendingPathComponent("SwiftTerm_SwiftTerm.bundle")
        try FileManager.default.createDirectory(at: resources, withIntermediateDirectories: true)
        let metallib = resources.appendingPathComponent("default.metallib")
        try Data().write(to: metallib)
        let near = try #require(Bundle(url: app))

        var scannedEverything = false
        func everything() -> [Bundle] {
            scannedEverything = true
            return []
        }
        let found = MetalTerminalRenderer.findMetallibURL(near: [near], everywhere: everything())

        #expect(found?.resolvingSymlinksInPath() == metallib.resolvingSymlinksInPath())
        #expect(!scannedEverything)
    }
}
#endif
