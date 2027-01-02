import class Foundation.FileHandle
import class Foundation.JSONEncoder

/// Prints a declaration for every combination of a type and a position, as JSON.
///
/// `Tests/BridgeJSGeneratedTests/compile.mjs` compiles them.
@main struct BridgeJSTestGen {
    struct Output: Encodable {
        var support: [String: String]
        var combinations: [Combination]
    }

    struct Combination: Encodable {
        var position: String
        var type: String
        var declaration: String
        /// Names of the support declarations it needs.
        var support: [String]
    }

    static func main() throws {
        let combinations = Position.allCases.flatMap { position in
            TypeSample.all.enumerated().compactMap { index, type in
                position.declaration(of: type, suffix: "\(index)").map {
                    Combination(position: position.rawValue, type: type.name, declaration: $0, support: type.support)
                }
            }
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]
        let output = Output(support: supportDeclarations, combinations: combinations)
        FileHandle.standardOutput.write(try encoder.encode(output))
    }
}
