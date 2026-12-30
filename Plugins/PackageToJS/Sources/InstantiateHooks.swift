import Foundation

/// A JavaScript module, shipped in a Swift target, whose exported functions
/// `instantiate.js` calls while instantiating the WebAssembly module.
struct InstantiateHooksInput {
    let targetName: String
    let targetDirectory: URL
    /// The path of the hooks module relative to the target directory, starting with "/"
    let path: String

    private struct Config: Decodable {
        let instantiateHooks: String?
    }

    /// Reads the `instantiateHooks` option of a target's BridgeJS configuration files.
    ///
    /// Like the BridgeJS options, `bridge-js.config.local.json` overrides `bridge-js.config.json`.
    ///
    /// - Returns: `nil` if the target doesn't use the option
    static func load(targetName: String, targetDirectory: URL) throws -> InstantiateHooksInput? {
        var path: String?
        for name in ["bridge-js.config.json", "bridge-js.config.local.json"] {
            let file = targetDirectory.appending(path: name)
            guard FileManager.default.fileExists(atPath: file.path) else { continue }
            do {
                let config = try JSONDecoder().decode(Config.self, from: Data(contentsOf: file))
                path = config.instantiateHooks ?? path
            } catch {
                throw PackageToJSError("Failed to parse \(file.path): \(error)")
            }
        }
        return path.map {
            InstantiateHooksInput(targetName: targetName, targetDirectory: targetDirectory, path: $0)
        }
    }

    /// The hooks module and every other file in its directory, which it may import or load.
    func files() throws -> [(source: URL, relativeOutputPath: String)] {
        guard let hooksModule = JavaScriptModulePath.resolve(path, relativeTo: targetDirectory),
            JavaScriptModulePath.isRegularFile(at: hooksModule)
        else {
            throw PackageToJSError(
                "The instantiateHooks module was not found at '\(path)' in target '\(targetName)'. "
                    + "It must be a .js or .mjs file, written as a path from the target directory that starts with '/'."
            )
        }
        let directoryPath = path.split(separator: "/").dropLast().map { "/" + $0 }.joined()
        let directory = hooksModule.deletingLastPathComponent()
        guard directory.path != targetDirectory.standardizedFileURL.path else {
            throw PackageToJSError(
                "The instantiateHooks module '\(path)' in target '\(targetName)' must be in a subdirectory, "
                    + "because its whole directory is copied into the package."
            )
        }
        let subpaths = try FileManager.default.subpathsOfDirectory(atPath: directory.resolvingSymlinksInPath().path)
        return subpaths.sorted().compactMap { subpath in
            let source = directory.appending(path: subpath)
            guard JavaScriptModulePath.isRegularFile(at: source) else { return nil }
            return (source, relativeOutputPath(of: directoryPath + "/" + subpath))
        }
    }

    private func relativeOutputPath(of path: String) -> String {
        ImportedJSModuleRegistry.SnippetFile(swiftModuleName: targetName, path: path).relativeOutputPath
    }

    /// The module that `instantiate.js` imports the hooks of every target from
    static func aggregateModule(_ hooks: [InstantiateHooksInput]) -> String {
        let imports = hooks.enumerated().map { index, input in
            let specifier = BridgeJSLink.escapeForJavaScriptStringLiteral(
                "./" + input.relativeOutputPath(of: input.path)
            )
            return "import * as hooks\(index) from \"\(specifier)\";\n"
        }
        let names = hooks.indices.map { "hooks\($0)" }.joined(separator: ", ")
        return imports.joined() + """

            /** @type {Pick<import("./instantiate.d").InstantiateOptions, "addToCoreImports" | "instrumentInstance">[]} */
            export const instantiateHooks = [\(names)];

            """
    }
}
