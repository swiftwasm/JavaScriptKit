import SwiftIfConfig
import SwiftSyntax

/// The build configuration BridgeJS gives SwiftExtract, so it never loads its
/// bundled default, which is not available in WebAssembly. `#if` directives
/// are removed from user sources before analysis.
struct BridgeJSBuildConfiguration: BuildConfiguration {
    func isCustomConditionSet(name: String) throws -> Bool { true }
    func hasFeature(name: String) throws -> Bool { true }
    func hasAttribute(name: String) throws -> Bool { true }
    func canImport(importPath: [(TokenSyntax, String)], version: CanImportVersion) throws -> Bool { true }
    func isActiveTargetOS(name: String) throws -> Bool { name == "WASI" }
    func isActiveTargetArchitecture(name: String) throws -> Bool { name == "wasm32" }
    func isActiveTargetEnvironment(name: String) throws -> Bool { false }
    func isActiveTargetRuntime(name: String) throws -> Bool { name == "_Native" }
    func isActiveTargetPointerAuthentication(name: String) throws -> Bool { name == "_none" }
    func isActiveTargetObjectFormat(name: String) throws -> Bool { name == "Wasm" }
    var targetPointerBitWidth: Int { 32 }
    var targetAtomicBitWidths: [Int] { [8, 16, 32, 64] }
    var endianness: Endianness { .little }
    var languageVersion: VersionTuple { VersionTuple(6) }
    var compilerVersion: VersionTuple {
        #if compiler(>=6.5)
        VersionTuple(6, 5)
        #elseif compiler(>=6.4)
        VersionTuple(6, 4)
        #else
        VersionTuple(6, 3)
        #endif
    }
}
