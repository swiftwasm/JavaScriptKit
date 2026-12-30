import Foundation
import SwiftParser
import SwiftSyntax
import Testing

@testable import BridgeJSLink
@testable import BridgeJSCore
@testable import BridgeJSSkeleton

func makeSkeleton(
    _ source: String,
    moduleName: String = "TestModule",
    dependencies: [(moduleName: String, skeleton: BridgeJSSkeleton)] = []
) throws -> BridgeJSSkeleton {
    let swiftAPI = SwiftToSkeleton(
        progress: .silent,
        moduleName: moduleName,
        exposeToGlobal: false,
        externalModuleIndex: ExternalModuleIndex(dependencies: dependencies)
    )
    swiftAPI.addSourceFile(Parser.parse(source: source), inputFilePath: "\(moduleName).swift")
    return try swiftAPI.finalize()
}

func expectDiagnostic(
    source: String,
    moduleName: String = "App",
    contains message: String,
    sourceLocation: Testing.SourceLocation = #_sourceLocation
) {
    do {
        _ = try makeSkeleton(source, moduleName: moduleName)
        Issue.record("Expected diagnostic but resolution succeeded", sourceLocation: sourceLocation)
    } catch let error as BridgeJSCoreDiagnosticError {
        let combined = error.diagnostics.map(\.diagnostic.message).joined(separator: "\n")
        #expect(combined.contains(message), sourceLocation: sourceLocation)
    } catch {
        Issue.record("Unexpected error: \(error)", sourceLocation: sourceLocation)
    }
}

/// The `module["name"] = ...` and `importObject["module"]["name"] = ...` assignments in the
/// generated JS, keyed by module.
func assignedImports(_ js: String) throws -> [String: Set<String>] {
    let regex = try NSRegularExpression(
        pattern: #"^\s*(?:importObject\["(\w+)"\]|(\w+))\["(\w+)"\] = "#,
        options: .anchorsMatchLines
    )
    let matches = regex.matches(in: js, range: NSRange(js.startIndex..., in: js))
    return matches.reduce(into: [:]) { result, match in
        let moduleRange = match.range(at: 1).location != NSNotFound ? match.range(at: 1) : match.range(at: 2)
        let module = String(js[Range(moduleRange, in: js)!])
        guard module != "importObject" else { return }
        let name = String(js[Range(match.range(at: 3), in: js)!])
        result[module, default: []].insert(name)
    }
}
