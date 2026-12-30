#if canImport(PackagePlugin)
// Import minimal Foundation APIs to speed up overload resolution
@preconcurrency import struct Foundation.URL
@preconcurrency import struct Foundation.Data
@preconcurrency import class Foundation.Process
@preconcurrency import class Foundation.ProcessInfo
@preconcurrency import class Foundation.FileManager
@preconcurrency import struct Foundation.CocoaError
@preconcurrency import func Foundation.fputs
@preconcurrency import func Foundation.exit

#if canImport(Darwin)
@preconcurrency import var Darwin.stderr
#elseif canImport(Glibc)
@preconcurrency import var Glibc.stderr
#elseif canImport(Musl)
@preconcurrency import var Musl.stderr
#elseif canImport(Android)
@preconcurrency import var Android.stderr
#elseif os(Windows)
@preconcurrency import var Foundation.stderr
#endif

import PackagePlugin

/// The main entry point for the PackageToJS plugin.
@main
struct PackageToJSPlugin: CommandPlugin {
    static let friendlyBuildDiagnostics:
        [@Sendable (_ build: PackageManager.BuildResult, _ arguments: [String]) -> String?] = [
            (
                // In case user misses the `--swift-sdk` option
                { build, arguments in
                    guard
                        build.logText.contains("ld.gold: --export-if-defined=__main_argc_argv: unknown option")
                            || build.logText.contains("-static-stdlib is no longer supported for Apple platforms")
                    else { return nil }
                    let didYouMean =
                        [
                            "swift", "package", "--swift-sdk", "wasm32-unknown-wasi", "js",
                        ] + arguments
                    return """
                        Please pass `--swift-sdk` to "swift package".

                        Did you mean this?
                            \(didYouMean.joined(separator: " "))
                        """
                }),
            (
                // In case selected Swift SDK version is not compatible with the Swift compiler version
                { build, arguments in
                    let regex =
                        #/module compiled with Swift (?<swiftSDKVersion>\d+\.\d+(?:\.\d+)?) cannot be imported by the Swift (?<compilerVersion>\d+\.\d+(?:\.\d+)?) compiler/#
                    guard let match = build.logText.firstMatch(of: regex) else { return nil }
                    let swiftSDKVersion = match.swiftSDKVersion
                    let compilerVersion = match.compilerVersion
                    return """
                        Swift versions mismatch:
                        - Swift SDK version: \(swiftSDKVersion)
                        - Swift compiler version: \(compilerVersion)

                        Please ensure you are using matching versions of the Swift SDK and Swift compiler.

                        1. Use 'swift --version' to check your Swift compiler version
                        2. Use 'swift sdk list' to check available Swift SDKs
                        3. Select a matching SDK version with --swift-sdk option
                        """
                }),
            (
                // In case selected toolchain is a Xcode toolchain, not OSS toolchain
                { build, arguments in
                    guard
                        build.logText.contains(
                            "No available targets are compatible with triple \"wasm32-unknown-wasi\""
                        )
                    else {
                        return nil
                    }
                    return """
                        The selected toolchain might be an Xcode toolchain, which doesn't support WebAssembly target.

                        Please use a swift.org Open Source toolchain with WebAssembly support.
                        See https://book.swiftwasm.org/getting-started/setup.html for more information.
                        """
                }),
            (
                // In case the SwiftPM target using BridgeJS didn't specify `.enableExperimentalFeature("Extern")`
                { build, arguments in
                    let possibleMessages: [String] = [
                        "@_extern requires '-enable-experimental-feature Extern'",
                        // Swift 6.2 and later quotes attributes in diagnostics
                        // https://github.com/swiftlang/swift/pull/80593
                        "'@_extern' requires '-enable-experimental-feature Extern'",
                    ]
                    guard possibleMessages.contains(where: build.logText.contains) else {
                        return nil
                    }
                    return """
                        The SwiftPM target using BridgeJS didn't specify `.enableExperimentalFeature("Extern")`.
                        Please add it to the target's `swiftSettings` configuration.

                        For example:
                        ```swift
                        dependencies: [...],
                        swiftSettings: [
                            .enableExperimentalFeature("Extern"),
                        ]
                        ```
                        """
                }),
        ]

    private func emitHintMessage(_ message: String) {
        printStderr("\n" + "\u{001B}[1m\u{001B}[97mHint:\u{001B}[0m " + message)
    }

    private func reportBuildFailure(
        _ build: PackageManager.BuildResult,
        _ arguments: [String]
    ) {
        for diagnostic in Self.friendlyBuildDiagnostics {
            if let message = diagnostic(build, arguments) {
                emitHintMessage(message)
                return
            }
        }
    }

    func performCommand(context: PluginContext, arguments: [String]) throws {
        do {
            if arguments.first == "test" {
                return try performTestCommand(context: context, arguments: Array(arguments.dropFirst()))
            }

            return try performBuildCommand(context: context, arguments: arguments)
        } catch let error as CocoaError where error.code == .fileWriteNoPermission {
            guard let filePath = error.filePath else { throw error }

            let packageDir = context.package.directoryURL
            printStderr("\n\u{001B}[1m\u{001B}[91merror:\u{001B}[0m \(error.localizedDescription)")

            if filePath.hasPrefix(packageDir.path) {
                // Emit hint for --allow-writing-to-package-directory if the destination path
                // is under the package directory
                let didYouMean =
                    [
                        "swift", "package", "--swift-sdk", "wasm32-unknown-wasi",
                        "plugin", "--allow-writing-to-package-directory",
                        "js",
                    ] + arguments
                emitHintMessage(
                    """
                    Please pass `--allow-writing-to-package-directory` to "swift package".

                    Did you mean this?
                        \(didYouMean.joined(separator: " "))
                    """
                )
            } else {
                // Emit hint for --allow-writing-to-directory <directory>
                // if the destination path is outside the package directory
                let didYouMean =
                    [
                        "swift", "package", "--swift-sdk", "wasm32-unknown-wasi",
                        "plugin", "--allow-writing-to-directory", "\(filePath)",
                        "js",
                    ] + arguments
                emitHintMessage(
                    """
                    Please pass `--allow-writing-to-directory <directory>` to "swift package".

                    Did you mean this?
                        \(didYouMean.joined(separator: " "))
                    """
                )
            }
            exit(1)
        }
    }

    static let JAVASCRIPTEVENTLOOP_PRODUCT_ID: Product.ID = "JavaScriptEventLoop"

    func performBuildCommand(context: PluginContext, arguments: [String]) throws {
        if arguments.contains(where: { ["-h", "--help"].contains($0) }) {
            printStderr(PackageToJS.BuildOptions.help())
            return
        }

        var extractor = ArgumentExtractor(arguments)
        let buildOptions = try PackageToJS.BuildOptions.parse(from: &extractor)

        if extractor.remainingArguments.count > 0 {
            printStderr(
                "Unexpected arguments: \(extractor.remainingArguments.joined(separator: " "))"
            )
            printStderr(PackageToJS.BuildOptions.help())
            exit(1)
        }

        // Build products
        let selfPackage = try findSelfPackage(in: context.package)
        let productName = try buildOptions.product ?? deriveDefaultProduct(package: context.package)
        let build = try buildWasm(
            productName: productName,
            selfPackage: selfPackage,
            context: context,
            options: buildOptions.packageOptions
        )
        guard build.succeeded else {
            reportBuildFailure(build, arguments)
            exit(1)
        }
        let skeletonCollector = SkeletonCollector(context: context)
        let skeletons = skeletonCollector.collectFromProduct(name: productName)
        let productArtifact = try build.findWasmArtifact(for: productName)
        let outputDir =
            if let outputPath = buildOptions.packageOptions.outputPath {
                URL(fileURLWithPath: outputPath)
            } else {
                context.pluginWorkDirectoryURL.appending(path: "Package")
            }
        var make = MiniMake(
            explain: buildOptions.packageOptions.explain,
            printProgress: self.printProgress
        )
        let planner = PackagingPlanner(
            options: buildOptions.packageOptions,
            context: context,
            selfPackage: selfPackage,
            skeletons: skeletons,
            instantiateHooks: try skeletonCollector.loadInstantiateHooks(),
            outputDir: outputDir,
            wasmProductArtifact: productArtifact,
            wasmFilename: productArtifact.lastPathComponent
        )
        let rootTask = try planner.planBuild(
            make: &make,
            buildOptions: buildOptions
        )
        cleanIfBuildGraphChanged(root: rootTask, make: make, context: context)
        print("Packaging...")
        let scope = MiniMake.VariableScope(variables: [:])
        try make.build(output: rootTask, scope: scope)
        print("Packaging finished")
    }

    func performTestCommand(context: PluginContext, arguments: [String]) throws {
        if arguments.contains(where: { ["-h", "--help"].contains($0) }) {
            printStderr(PackageToJS.TestOptions.help())
            return
        }

        var extractor = ArgumentExtractor(arguments)
        let testOptions = try PackageToJS.TestOptions.parse(from: &extractor)

        if extractor.remainingArguments.count > 0 {
            printStderr(
                "Unexpected arguments: \(extractor.remainingArguments.joined(separator: " "))"
            )
            printStderr(PackageToJS.TestOptions.help())
            exit(1)
        }

        let selfPackage = try findSelfPackage(in: context.package)
        let productName = "\(context.package.displayName)PackageTests"
        let build = try buildWasm(
            productName: productName,
            selfPackage: selfPackage,
            context: context,
            options: testOptions.packageOptions
        )
        guard build.succeeded else {
            reportBuildFailure(build, arguments)
            exit(1)
        }

        let skeletonCollector = SkeletonCollector(context: context)
        let skeletons = skeletonCollector.collectFromTests()

        // NOTE: Find the product artifact(s) from the default build directory
        //       because PackageManager.BuildResult doesn't include the
        //       product artifact for tests.
        //       This doesn't work when `--scratch-path` is used but
        //       we don't have a way to guess the correct path. (we can find
        //       the path by building a dummy executable product but it's
        //       not worth the overhead)
        let productArtifacts = try findTestProductArtifacts(
            productName: productName,
            context: context,
            options: testOptions.packageOptions
        )

        let baseOutputDir =
            if let outputPath = testOptions.packageOptions.outputPath {
                URL(fileURLWithPath: outputPath)
            } else {
                context.pluginWorkDirectoryURL.appending(path: "PackageTests")
            }

        // With multiple runners, package what they share into the base directory once: the
        // test harness's npm dependencies, and the glue describing every test target that
        // preludes import by a fixed path. Each runner is packaged into a subdirectory of
        // it.
        let hasSharedArtifacts = productArtifacts.count > 1
        if hasSharedArtifacts, let firstArtifact = productArtifacts.first {
            var make = MiniMake(
                explain: testOptions.packageOptions.explain,
                printProgress: self.printProgress
            )
            let planner = PackagingPlanner(
                options: testOptions.packageOptions,
                context: context,
                selfPackage: selfPackage,
                skeletons: skeletons,
                outputDir: baseOutputDir,
                wasmProductArtifact: firstArtifact,
                wasmFilename: firstArtifact.lastPathComponent.hasSuffix(".wasm")
                    ? firstArtifact.lastPathComponent
                    : firstArtifact.lastPathComponent + ".wasm"
            )
            let rootTask = try planner.planSharedTestArtifacts(make: &make)
            print("Packaging shared test artifacts...")
            try make.build(output: rootTask, scope: MiniMake.VariableScope(variables: [:]))
        }

        // The native build system links every test target into a single combined
        // `<Package>PackageTests` binary, but SwiftBuild produces one runner per test
        // target. Package and run each artifact. When there is more than one, give each its
        // own output subdirectory and build fingerprint so their harnesses don't clobber one
        // another, and keep going after a failure so every target's results are reported.
        var anyTestFailed = false
        for productArtifact in productArtifacts {
            let runnerName = productArtifact.deletingPathExtension().lastPathComponent
            let outputDir =
                productArtifacts.count == 1
                ? baseOutputDir
                : baseOutputDir.appending(path: runnerName)

            var make = MiniMake(
                explain: testOptions.packageOptions.explain,
                printProgress: self.printProgress
            )
            // Generate the glue from what this binary actually links in: the combined
            // binary holds every test target, while a per-target runner holds one.
            let runnerCollector = runnerSkeletonCollector(
                runnerName: runnerName,
                isCombinedBinary: !hasSharedArtifacts,
                context: context,
                aggregated: skeletonCollector
            )
            let planner = PackagingPlanner(
                options: testOptions.packageOptions,
                context: context,
                selfPackage: selfPackage,
                skeletons: runnerCollector.skeletons,
                instantiateHooks: try runnerCollector.loadInstantiateHooks(),
                outputDir: outputDir,
                wasmProductArtifact: productArtifact,
                // If the product artifact doesn't have a .wasm extension, add it
                // to deliver it with the correct MIME type when serving the test
                // files for browser tests.
                wasmFilename: productArtifact.lastPathComponent.hasSuffix(".wasm")
                    ? productArtifact.lastPathComponent
                    : productArtifact.lastPathComponent + ".wasm"
            )
            let (rootTask, binDir) = try planner.planTestBuild(
                make: &make,
                installNodeModules: !hasSharedArtifacts
            )
            cleanIfBuildGraphChanged(
                root: rootTask,
                make: make,
                context: context,
                fingerprintName: productArtifacts.count == 1 ? "minimake.json" : "minimake-\(runnerName).json"
            )
            if productArtifacts.count == 1 {
                print("Packaging tests...")
            } else {
                print("Packaging tests for '\(runnerName)'...")
            }
            let scope = MiniMake.VariableScope(variables: [:])
            try make.build(output: rootTask, scope: scope)
            print("Packaging tests finished")

            if !testOptions.buildOnly {
                let testRunner = scope.resolve(path: binDir.appending(path: "test.js"))
                do {
                    try PackageToJS.runTest(
                        testRunner: testRunner,
                        currentDirectoryURL: context.pluginWorkDirectoryURL,
                        outputDir: outputDir,
                        testOptions: testOptions
                    )
                } catch {
                    // Keep running the remaining test runners, but remember the failure so
                    // the overall command still exits non-zero.
                    printStderr("\(runnerName): \(error)")
                    anyTestFailed = true
                }
            }
        }

        if anyTestFailed {
            exit(1)
        }
    }

    /// The collector that visited the targets a single test binary links in.
    ///
    /// The native build system links every test target into one binary, so it gets the
    /// collector of all of them. SwiftBuild produces a `<TestTarget>-test-runner` per test
    /// target, which only exposes that target and its dependencies.
    private func runnerSkeletonCollector(
        runnerName: String,
        isCombinedBinary: Bool,
        context: PluginContext,
        aggregated: SkeletonCollector
    ) -> SkeletonCollector {
        let testRunnerSuffix = "-test-runner"
        guard !isCombinedBinary, runnerName.hasSuffix(testRunnerSuffix) else {
            return aggregated
        }
        let targetName = String(runnerName.dropLast(testRunnerSuffix.count))
        let collector = SkeletonCollector(context: context)
        _ = collector.collectFromTest(targetName: targetName)
        return collector
    }

    /// Locate the test product artifact(s) to run.
    ///
    /// The native build system links all test targets into a single combined
    /// `<Package>PackageTests` binary. SwiftBuild instead emits one
    /// `<TestTarget>-test-runner.wasm` per test target and only an aggregate
    /// orchestration product, so fall back to discovering those runners.
    private func findTestProductArtifacts(
        productName: String,
        context: PluginContext,
        options: PackageToJS.PackageOptions
    ) throws -> [URL] {
        let fileManager = FileManager.default
        let packageDir = context.package.directoryURL
        let configuration = (options.configuration ?? "debug").lowercased()

        // Native combined test binary.
        for fileExtension in ["wasm", "xctest"] {
            let path = packageDir.appending(path: ".build/\(configuration)/\(productName).\(fileExtension)").path
            if fileManager.fileExists(atPath: path) {
                return [URL(fileURLWithPath: path)]
            }
        }

        // SwiftBuild per-test-target runners:
        //   .build/out/Products/<Config>-webassembly-wasm32/<TestTarget>-test-runner.wasm
        let productsDir = packageDir.appending(path: ".build/out/Products")
        if let configDirs = try? fileManager.contentsOfDirectory(
            at: productsDir,
            includingPropertiesForKeys: nil
        ) {
            let wasmConfigDirs = configDirs.filter { $0.lastPathComponent.hasSuffix("-webassembly-wasm32") }
            let chosenDir =
                wasmConfigDirs.first { $0.lastPathComponent.lowercased().hasPrefix(configuration) }
                ?? wasmConfigDirs.first
            if let chosenDir,
                let entries = try? fileManager.contentsOfDirectory(at: chosenDir, includingPropertiesForKeys: nil)
            {
                let runners =
                    entries
                    .filter { $0.lastPathComponent.hasSuffix("-test-runner.wasm") }
                    .sorted { $0.lastPathComponent < $1.lastPathComponent }
                if !runners.isEmpty {
                    return runners
                }
            }
        }

        throw PackageToJSError(
            "Failed to find '\(productName).wasm' or '\(productName).xctest' (native build system), "
                + "or any '*-test-runner.wasm' under .build/out/Products (swiftbuild build system)"
        )
    }

    private func buildWasm(
        productName: String,
        selfPackage: Package,
        context: PluginContext,
        options: PackageToJS.PackageOptions
    ) throws
        -> PackageManager.BuildResult
    {
        let buildConfiguration: PackageManager.BuildConfiguration
        if let configuration = options.configuration {
            guard let _buildConfiguration = PackageManager.BuildConfiguration(rawValue: configuration) else {
                fatalError("Invalid build configuration: \(configuration)")
            }
            buildConfiguration = _buildConfiguration
        } else {
            buildConfiguration = .inherit
        }
        var parameters = PackageManager.BuildParameters(
            configuration: buildConfiguration,
            logging: options.verbose ? .verbose : .concise
        )
        parameters.echoLogs = true
        parameters.otherSwiftcFlags = ["-color-diagnostics"]
        if !isBuildingForEmbedded(selfPackage: selfPackage) {
            // NOTE: We only support static linking for now, and the new SwiftDriver
            // does not infer `-static-stdlib` for WebAssembly targets intentionally
            // for future dynamic linking support.
            parameters.otherSwiftcFlags += [
                "-static-stdlib", "-Xclang-linker", "-mexec-model=reactor",
            ]
            parameters.otherLinkerFlags += [
                "--export-if-defined=__main_argc_argv"
            ]

            // Enable code coverage options if requested
            if options.enableCodeCoverage {
                parameters.otherSwiftcFlags += ["-profile-coverage-mapping", "-profile-generate"]
                parameters.otherCFlags += ["-fprofile-instr-generate", "-fcoverage-mapping"]
            }
        }
        return try self.packageManager.build(.product(productName), parameters: parameters)
    }

    /// Check if the build is for embedded WebAssembly
    private func isBuildingForEmbedded(selfPackage: Package) -> Bool {
        if let rawValue = ProcessInfo.processInfo.environment["JAVASCRIPTKIT_EXPERIMENTAL_EMBEDDED_WASM"],
            let value = Bool(rawValue), value
        {
            return true
        }
        let coreTarget = selfPackage.targets.first { $0.name == "JavaScriptKit" }
        guard let swiftTarget = coreTarget as? SwiftSourceModuleTarget else {
            return false
        }
        // SwiftPM defines "Embedded" compilation condition when `Embedded` experimental
        // feature is enabled.
        // TODO: This should be replaced with a proper trait-based solution in the future.
        return swiftTarget.compilationConditions.contains("Embedded")
    }

    /// Find JavaScriptKit package in the dependencies of the given package recursively
    private func findSelfPackage(in package: Package) throws -> Package {
        guard
            let selfPackage = findPackageInDependencies(
                package: package,
                // NOTE: We use JavaScriptEventLoop product to find the JavaScriptKit package
                // instead of JavaScriptKit product because SwiftPM in 6.0 does not returns
                // product information for JavaScriptKit product for some reason (very likely
                // a bug in SwiftPM).
                including: Self.JAVASCRIPTEVENTLOOP_PRODUCT_ID
            )
        else {
            throw PackageToJSError("Failed to find JavaScriptKit in dependencies!?")
        }
        return selfPackage
    }

    /// Clean if the build graph of the packaging process has changed
    ///
    /// This is especially important to detect user changes debug/release
    /// configurations, which leads to placing the .wasm file in a different
    /// path.
    private func cleanIfBuildGraphChanged(
        root: MiniMake.TaskKey,
        make: MiniMake,
        context: PluginContext,
        fingerprintName: String = "minimake.json"
    ) {
        let buildFingerprint = context.pluginWorkDirectoryURL.appending(path: fingerprintName)
        let lastBuildFingerprint = try? Data(contentsOf: buildFingerprint)
        let currentBuildFingerprint = try? make.computeFingerprint(root: root)
        if lastBuildFingerprint != currentBuildFingerprint {
            printStderr("Build graph changed, cleaning...")
            make.cleanEverything(scope: MiniMake.VariableScope(variables: [:]))
        }
        try? currentBuildFingerprint?.write(to: buildFingerprint)
    }

    private func printProgress(context: MiniMake.ProgressPrinter.Context, message: String) {
        let buildCwd = FileManager.default.currentDirectoryPath
        let outputPath = context.scope.resolve(path: context.subject.output).path
        let displayName =
            outputPath.hasPrefix(buildCwd + "/")
            ? String(outputPath.dropFirst(buildCwd.count + 1)) : outputPath
        printStderr("[\(context.built + 1)/\(context.total)] \(displayName): \(message)")
    }
}

private func printStderr(_ message: String) {
    fputs(message + "\n", stderr)
}

// MARK: - Options parsing

extension ArgumentExtractor {
    mutating func extractPlatformOption(named name: String) throws -> PackageToJS.PackageOptions.Platform {
        guard let stringValue = self.extractOption(named: name).last else {
            return .browser
        }

        guard let platform = PackageToJS.PackageOptions.Platform(rawValue: stringValue) else {
            throw PackageToJSError(
                "Invalid platform: \(stringValue), expected one of \(PackageToJS.PackageOptions.Platform.allCases.map(\.rawValue).joined(separator: ", "))"
            )
        }
        return platform
    }

    mutating func extractWASIRuntimeOption(named name: String) throws -> PackageToJS.PackageOptions.WASIRuntime {
        guard let stringValue = self.extractOption(named: name).last else {
            return .browserWASIShim
        }

        guard let runtime = PackageToJS.PackageOptions.WASIRuntime(rawValue: stringValue) else {
            throw PackageToJSError(
                "Invalid WASI runtime: \(stringValue), expected one of \(PackageToJS.PackageOptions.WASIRuntime.allCases.map(\.rawValue).joined(separator: ", "))"
            )
        }
        return runtime
    }
}

extension PackageToJS.PackageOptions {
    static func parse(from extractor: inout ArgumentExtractor) throws -> PackageToJS.PackageOptions {
        let outputPath = extractor.extractOption(named: "output").last
        let configuration: String? =
            (extractor.extractOption(named: "configuration") + extractor.extractSingleDashOption(named: "c")).last
        let packageName = extractor.extractOption(named: "package-name").last
        let defaultPlatform = try extractor.extractPlatformOption(named: "default-platform")
        let wasiRuntime = try extractor.extractWASIRuntimeOption(named: "wasi-runtime")
        let explain = extractor.extractFlag(named: "explain")
        let useCDN = extractor.extractFlag(named: "use-cdn")
        let verbose = extractor.extractFlag(named: "verbose")
        let enableCodeCoverage = extractor.extractFlag(named: "enable-code-coverage")
        return PackageToJS.PackageOptions(
            outputPath: outputPath,
            configuration: configuration,
            packageName: packageName,
            defaultPlatform: defaultPlatform,
            wasiRuntime: wasiRuntime,
            explain: explain != 0,
            verbose: verbose != 0,
            useCDN: useCDN != 0,
            enableCodeCoverage: enableCodeCoverage != 0
        )
    }

    static func optionsHelp() -> String {
        return """
              --output <path>            Path to the output directory (default: .build/plugins/PackageToJS/outputs/Package)
              -c, --configuration <name> The build configuration to use (values: debug, release; default: debug)
              --package-name <name>      Name of the package (default: lowercased Package.swift name)
              --default-platform <name>  Target platform for generated JavaScript (values: \(PackageToJS.PackageOptions.Platform.allCases.map(\.rawValue).joined(separator: ", ")); default: \(PackageToJS.PackageOptions.Platform.browser))
              --wasi-runtime <name>      WASI runtime for generated JavaScript (values: \(PackageToJS.PackageOptions.WASIRuntime.allCases.map(\.rawValue).joined(separator: ", ")); default: \(PackageToJS.PackageOptions.WASIRuntime.browserWASIShim.rawValue))
              --use-cdn                  Whether to use CDN for dependency packages
              --enable-code-coverage     Whether to enable code coverage collection
              --explain                  Whether to explain the build plan
              --verbose                  Whether to print verbose output
            """
    }
}

extension PackageToJS.BuildOptions {
    static func parse(from extractor: inout ArgumentExtractor) throws -> PackageToJS.BuildOptions {
        let product = extractor.extractOption(named: "product").last
        let noOptimize = extractor.extractFlag(named: "no-optimize")
        let rawDebugInfoFormat = extractor.extractOption(named: "debug-info-format").last
        var debugInfoFormat: PackageToJS.DebugInfoFormat = .none
        if let rawDebugInfoFormat = rawDebugInfoFormat {
            guard let format = PackageToJS.DebugInfoFormat(rawValue: rawDebugInfoFormat) else {
                fatalError(
                    "Invalid debug info format: \(rawDebugInfoFormat), expected one of \(PackageToJS.DebugInfoFormat.allCases.map(\.rawValue).joined(separator: ", "))"
                )
            }
            debugInfoFormat = format
        }
        let packageOptions = try PackageToJS.PackageOptions.parse(from: &extractor)
        return PackageToJS.BuildOptions(
            product: product,
            noOptimize: noOptimize != 0,
            debugInfoFormat: debugInfoFormat,
            packageOptions: packageOptions
        )
    }

    static func help() -> String {
        return """
            OVERVIEW: Builds a JavaScript module from a Swift package.

            USAGE: swift package --swift-sdk <swift-sdk> [SwiftPM options] js [options] [subcommand]

            OPTIONS:
              --product <product>        Product to build (default: executable target if there's only one)
              --no-optimize              Whether to disable wasm-opt optimization
              --debug-info-format        The format of debug info to keep in the final wasm file (values: none, dwarf, name; default: none)
            \(PackageToJS.PackageOptions.optionsHelp())

            SUBCOMMANDS:
              test  Builds and runs tests

            EXAMPLES:
              $ swift package --swift-sdk wasm32-unknown-wasi js
              # Build a specific product
              $ swift package --swift-sdk wasm32-unknown-wasi js --product Example
              # Build in release configuration
              $ swift package --swift-sdk wasm32-unknown-wasi js -c release

              # Run tests
              $ swift package --swift-sdk wasm32-unknown-wasi js test
            """
    }
}

extension PackageToJS.TestOptions {
    static func parse(from extractor: inout ArgumentExtractor) throws -> PackageToJS.TestOptions {
        let buildOnly = extractor.extractFlag(named: "build-only")
        let listTests = extractor.extractFlag(named: "list-tests")
        let filter = extractor.extractOption(named: "filter")
        let prelude = extractor.extractOption(named: "prelude").last
        let environment = extractor.extractOption(named: "environment").last
        let inspect = extractor.extractFlag(named: "inspect")
        let playwrightExpose = extractor.extractOption(named: "playwright-expose").last
        let extraNodeArguments = extractor.extractSingleDashOption(named: "Xnode")
        let packageOptions = try PackageToJS.PackageOptions.parse(from: &extractor)
        var options = PackageToJS.TestOptions(
            buildOnly: buildOnly != 0,
            listTests: listTests != 0,
            filter: filter,
            prelude: prelude,
            environment: environment,
            inspect: inspect != 0,
            playwrightExpose: playwrightExpose,
            extraNodeArguments: extraNodeArguments,
            packageOptions: packageOptions
        )

        if !options.buildOnly, !options.packageOptions.useCDN {
            options.packageOptions.useCDN = true
        }

        return options
    }

    static func help() -> String {
        return """
            OVERVIEW: Builds and runs tests

            USAGE: swift package --swift-sdk <swift-sdk> [SwiftPM options] js test [options]

            OPTIONS:
              --build-only               Whether to build only
              --prelude <path>           Path to the prelude script
              --environment <name>       The environment to use for the tests (values: node, browser; default: node)
              --inspect                  Whether to run tests in the browser with inspector enabled
              --playwright-expose <path> Path to script defining Playwright exposed functions
              -Xnode <args>              Extra arguments to pass to Node.js
            \(PackageToJS.PackageOptions.optionsHelp())

            EXAMPLES:
              $ swift package --swift-sdk wasm32-unknown-wasi js test
              $ swift package --swift-sdk wasm32-unknown-wasi js test --environment browser
              # Just build tests, don't run them
              $ swift package --swift-sdk wasm32-unknown-wasi js test --build-only
              $ node .build/plugins/PackageToJS/outputs/PackageTests/bin/test.js
            """
    }
}

// MARK: - PackagePlugin helpers

extension ArgumentExtractor {
    fileprivate mutating func extractSingleDashOption(named name: String) -> [String] {
        let parts = remainingArguments.split(separator: "--", maxSplits: 1, omittingEmptySubsequences: false)
        var args = Array(parts[0])
        let literals = Array(parts.count == 2 ? parts[1] : [])

        var values: [String] = []
        var idx = 0
        while idx < args.count {
            var arg = args[idx]
            if arg == "-\(name)" {
                args.remove(at: idx)
                if idx < args.count {
                    let val = args[idx]
                    values.append(val)
                    args.remove(at: idx)
                }
            } else if arg.starts(with: "-\(name)=") {
                args.remove(at: idx)
                arg.removeFirst(2 + name.count)
                values.append(arg)
            } else {
                idx += 1
            }
        }

        self = ArgumentExtractor(args + literals)
        return values
    }
}

/// Derive default product from the package
/// - Returns: The name of the product to build
/// - Throws: `PackageToJSError` if there's no executable product or if there's more than one
internal func deriveDefaultProduct(package: Package) throws -> String {
    let executableProducts = package.products(ofType: ExecutableProduct.self)
    guard !executableProducts.isEmpty else {
        throw PackageToJSError(
            "Make sure there's at least one executable product in your Package.swift"
        )
    }
    guard executableProducts.count == 1 else {
        throw PackageToJSError(
            "Failed to disambiguate the product. Pass one of \(executableProducts.map(\.name).joined(separator: ", ")) to the --product option"
        )

    }
    return executableProducts[0].name
}

extension PackageManager.BuildResult {
    /// Find `.wasm` executable artifact
    internal func findWasmArtifact(for product: String) throws -> URL {
        let executables = self.builtArtifacts.filter {
            ($0.kind == .executable) && ($0.url.lastPathComponent == "\(product).wasm")
        }
        guard !executables.isEmpty else {
            throw PackageToJSError(
                "Failed to find '\(product).wasm' from executable artifacts of product '\(product)'"
            )
        }
        guard executables.count == 1, let executable = executables.first else {
            throw PackageToJSError(
                "Failed to disambiguate executable product artifacts from \(executables.map(\.url.path).joined(separator: ", "))"
            )
        }
        return executable.url
    }
}

/// Find the package that contains the product with the given name
/// - Parameters:
///   - package: The package to search in
///   - productName: The name of the product to find
/// - Returns: The package that contains the product with the given name
/// - Note: Why not use `Package.ID`? `Package.ID` is not always equal to the package repository name
///   as it's derived from the directory name when the package is dependent on another package as a
//    local package.
private func findPackageInDependencies(package: Package, including productName: String) -> Package? {
    var visited: Set<Package.ID> = []
    func visit(package: Package) -> Package? {
        if visited.contains(package.id) { return nil }
        visited.insert(package.id)
        for product in package.products {
            if product.name == productName {
                return package
            }
        }
        for dependency in package.dependencies {
            if let found = visit(package: dependency.package) {
                return found
            }
        }
        return nil
    }
    return visit(package: package)
}

class SkeletonCollector {
    private var visitedProducts: Set<Product.ID> = []
    private var visitedTargets: Set<Target.ID> = []

    var skeletons: [BridgeJSSkeletonInput] = []
    /// The visited Swift targets, each one after its dependencies
    private var swiftTargets: [SwiftSourceModuleTarget] = []
    let skeletonFile = "BridgeJS.json"
    let context: PluginContext

    init(context: PluginContext) {
        self.context = context
    }

    func collectFromProduct(name: String) -> [BridgeJSSkeletonInput] {
        guard let product = context.package.products.first(where: { $0.name == name }) else {
            return []
        }
        visit(product: product, package: context.package)
        return skeletons
    }

    func collectFromTests() -> [BridgeJSSkeletonInput] {
        for test in testTargets {
            visit(target: test, package: context.package)
        }
        return skeletons
    }

    /// Collect the skeletons of a single test target and everything it links in.
    func collectFromTest(targetName: String) -> [BridgeJSSkeletonInput] {
        guard let test = testTargets.first(where: { $0.name == targetName }) else {
            return []
        }
        visit(target: test, package: context.package)
        return skeletons
    }

    /// Load the instantiate hooks of the visited targets, in the order they are called.
    func loadInstantiateHooks() throws -> [InstantiateHooksInput] {
        try swiftTargets.compactMap {
            try InstantiateHooksInput.load(targetName: $0.name, targetDirectory: $0.directoryURL)
        }
    }

    private var testTargets: [Target] {
        context.package.targets.filter {
            guard let target = $0 as? SwiftSourceModuleTarget else { return false }
            return target.kind == .test
        }
    }

    private func visit(product: Product, package: Package) {
        if visitedProducts.contains(product.id) { return }
        visitedProducts.insert(product.id)
        for target in product.targets {
            visit(target: target, package: package)
        }
    }

    private func visit(target: Target, package: Package) {
        if visitedTargets.contains(target.id) { return }
        visitedTargets.insert(target.id)
        if let sourceModuleTarget = target as? SourceModuleTarget {
            if sourceModuleTarget.kind == .macro {
                return
            }
        }
        if let target = target as? SwiftSourceModuleTarget {
            let candidates = [
                target.directoryURL.appending(path: "Generated/JavaScript").appending(path: skeletonFile),
                BridgeJSPluginPaths.skeletonURL(
                    targetName: target.name,
                    packageID: package.id,
                    commandPluginWorkDirectoryURL: context.pluginWorkDirectoryURL
                ),
            ]
            for skeletonURL in candidates {
                if FileManager.default.fileExists(atPath: skeletonURL.path) {
                    skeletons.append(
                        BridgeJSSkeletonInput(
                            source: skeletonURL,
                            targetDirectory: target.directoryURL
                        )
                    )
                }
            }
        }

        var packageByProduct: [Product.ID: Package] = [:]
        for packageDependency in package.dependencies {
            for product in packageDependency.package.products {
                packageByProduct[product.id] = packageDependency.package
            }
        }

        for dependency in target.dependencies {
            switch dependency {
            case .product(let product):
                visit(product: product, package: packageByProduct[product.id]!)
            case .target(let target):
                visit(target: target, package: package)
            @unknown default:
                continue
            }
        }

        if let target = target as? SwiftSourceModuleTarget {
            swiftTargets.append(target)
        }
    }
}

extension PackagingPlanner {
    init(
        options: PackageToJS.PackageOptions,
        context: PluginContext,
        selfPackage: Package,
        skeletons: [BridgeJSSkeletonInput],
        instantiateHooks: [InstantiateHooksInput] = [],
        outputDir: URL,
        wasmProductArtifact: URL,
        wasmFilename: String
    ) {
        let outputBaseName = outputDir.lastPathComponent
        let configuration = PackageToJS.deriveBuildConfiguration(wasmProductArtifact: wasmProductArtifact)
        let system = DefaultPackagingSystem(printWarning: printStderr, which: which(_:))
        self.init(
            options: options,
            packageId: context.package.id,
            intermediatesDir: BuildPath(
                absolute: context.pluginWorkDirectoryURL.appending(path: outputBaseName + ".tmp").path
            ),
            selfPackageDir: BuildPath(absolute: selfPackage.directoryURL.path),
            skeletons: skeletons,
            instantiateHooks: instantiateHooks,
            outputDir: BuildPath(absolute: outputDir.path),
            wasmProductArtifact: BuildPath(absolute: wasmProductArtifact.path),
            wasmFilename: wasmFilename,
            configuration: configuration,
            system: system
        )
    }
}

#endif
