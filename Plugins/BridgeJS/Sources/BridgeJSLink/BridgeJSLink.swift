import class Foundation.JSONDecoder
import struct Foundation.Data
#if canImport(BridgeJSSkeleton)
import BridgeJSSkeleton
#endif
#if canImport(BridgeJSUtilities)
import BridgeJSUtilities
#endif

public struct BridgeJSLink {
    var skeletons: [BridgeJSSkeleton] = []
    /// Whether to track the lifetime of Swift objects.
    ///
    /// This is useful for debugging memory issues.
    let enableLifetimeTracking: Bool = false
    private let namespaceBuilder = NamespaceBuilder()
    private let intrinsicRegistry = JSIntrinsicRegistry()
    private let importedModuleRegistry = ImportedJSModuleRegistry()

    public init(
        skeletons: [BridgeJSSkeleton] = []
    ) {
        self.skeletons = skeletons
    }

    /// The identity mode from the config file, resolved from skeletons.
    var configIdentityMode: String {
        skeletons.compactMap(\.exported).compactMap(\.identityMode).first ?? "none"
    }

    var hasGenerics: Bool {
        skeletons.contains { $0.imported?.hasGenericDeclarations ?? false }
    }

    /// Whether a class should use identity caching based on its annotation and the config default.
    private func shouldUseIdentityCache(for klass: ExportedClass) -> Bool {
        // Per-class annotation takes priority
        if let classOverride = klass.identityMode {
            return classOverride
        }
        // Fall back to config default
        return configIdentityMode == "pointer"
    }

    @discardableResult
    mutating func addSkeletonFile(data: Data) throws -> BridgeJSSkeleton {
        do {
            let unified = try JSONDecoder().decode(BridgeJSSkeleton.self, from: data)
            skeletons.append(unified)
            return unified
        } catch {
            struct SkeletonDecodingError: Error, CustomStringConvertible {
                let description: String
            }
            throw SkeletonDecodingError(
                description: """
                    Failed to decode skeleton file: \(error)

                    This file appears to be in an old format. Please regenerate skeleton files using:
                      bridge-js generate --module-name <name> --target-dir <dir> --output-skeleton <path> ...
                    """
            )
        }
    }

    let swiftHeapObjectClassDts = """
        /// Represents a Swift heap object like a class instance or an actor instance.
        export interface SwiftHeapObject {
            /// Release the heap object.
            ///
            /// Note: Calling this method will release the heap object and it will no longer be accessible.
            release(): void;
        }
        """

    let lifetimeTrackingClassJs = """
        const TRACKING = {
            wrap: (pointer, deinit, prototype, state) => {
                console.log(JSON.stringify({ DEBUG: true, event: "WRP", class: prototype.constructor.name, state }));
            },
            release: (obj) => {
                console.log(JSON.stringify({ DEBUG: true, event: "REL", class: obj.constructor.name, state: obj.__swiftHeapObjectState }));
            },
            finalization: (state) => {
                console.log(JSON.stringify({ DEBUG: true, event: "FIN", state }));
            }
        };
        """

    var swiftHeapObjectClassJs: String {
        var output = ""
        if enableLifetimeTracking {
            output += lifetimeTrackingClassJs + "\n"
        }
        output += """
            const swiftHeapObjectFinalizationRegistry = (typeof FinalizationRegistry === "undefined") ? { register: () => {}, unregister: () => {} } : new FinalizationRegistry((state) => {

            """
        if enableLifetimeTracking {
            output += "        TRACKING.finalization(state);\n"
        }
        output += """
                if (state.hasReleased) {
                    return;
                }
                state.hasReleased = true;
                state.identityMap?.delete(state.pointer);
                state.deinit(state.pointer);
            });

            /// Represents a Swift heap object like a class instance or an actor instance.
            class SwiftHeapObject {
                static __wrap(pointer, deinit, prototype, identityCache) {
                    pointer = pointer >>> 0;
                    const makeFresh = (identityMap) => {
                        const obj = Object.create(prototype);
                        const state = { pointer, deinit, hasReleased: false, identityMap };

            """
        if enableLifetimeTracking {
            output += "            TRACKING.wrap(pointer, deinit, prototype, state);\n"
        }
        output += """
                        obj.pointer = pointer;
                        obj.__swiftHeapObjectState = state;
                        swiftHeapObjectFinalizationRegistry.register(obj, state, state);
                        if (identityMap) {
                            identityMap.set(pointer, new WeakRef(obj));
                        }
                        return obj;
                    };

                    if (!identityCache) {
                        return makeFresh(null);
                    }

                    const cached = identityCache.get(pointer)?.deref();
                    if (cached && !cached.__swiftHeapObjectState.hasReleased) {
                        deinit(pointer);
                        return cached;
                    }
                    if (identityCache.has(pointer)) {
                        identityCache.delete(pointer);
                    }

                    return makeFresh(identityCache);
                }

                release() {

            """
        if enableLifetimeTracking {
            output += "            TRACKING.release(this);\n"
        }
        output += """
                    const state = this.__swiftHeapObjectState;
                    if (state.hasReleased) {
                        return;
                    }
                    state.hasReleased = true;
                    swiftHeapObjectFinalizationRegistry.unregister(state);
                    state.identityMap?.delete(state.pointer);
                    state.deinit(state.pointer);
                }
            }
            """
        return output
    }

    fileprivate struct LinkData {
        var exportsLines: [String] = []
        var classLines: [String] = []
        var dtsExportLines: [String] = []
        var dtsClassLines: [String] = []
        var topLevelTypeLines: [String] = []
        var topLevelDtsTypeLines: [String] = []
        var importObjectBuilders: [ImportObjectBuilder] = []
        var enumStaticAssignments: [String] = []
        var needsImportsObject: Bool = false
    }

    private func collectLinkData() throws -> LinkData {
        var data = LinkData()

        // Swift heap object class definitions
        if skeletons.contains(where: { $0.exported?.classes.isEmpty == false }) {
            data.classLines.append(
                contentsOf: swiftHeapObjectClassJs.split(separator: "\n", omittingEmptySubsequences: false).map {
                    String($0)
                }
            )
            data.dtsClassLines.append(
                contentsOf: swiftHeapObjectClassDts.split(separator: "\n", omittingEmptySubsequences: false).map {
                    String($0)
                }
            )
        }

        // Process exported skeletons
        for unified in skeletons {
            guard let skeleton = unified.exported else { continue }
            // Process classes
            for klass in skeleton.classes {
                let (jsType, dtsType) = try renderExportedClass(klass)
                data.classLines.append(contentsOf: jsType)
                data.dtsClassLines.append(contentsOf: dtsType)
            }

            // Process enums - collect top-level definitions and export entries
            var enumExportEntries: [(js: [String], dts: [String])] = []
            for enumDefinition in skeleton.enums {
                let (jsTopLevel, jsExportEntry, dtsType, dtsExportEntry) = try renderExportedEnum(enumDefinition)

                // Add top-level JS const definition
                if enumDefinition.enumType != .namespace {
                    var exportedJsEnum = jsTopLevel
                    if !exportedJsEnum.isEmpty && exportedJsEnum[0].hasPrefix("const ") {
                        exportedJsEnum[0] = "export " + exportedJsEnum[0]
                    }
                    data.topLevelTypeLines.append(contentsOf: exportedJsEnum)
                    data.topLevelDtsTypeLines.append(contentsOf: dtsType)
                }

                if !jsExportEntry.isEmpty || !dtsExportEntry.isEmpty {
                    enumExportEntries.append((js: jsExportEntry, dts: dtsExportEntry))
                }
            }

            for structDefinition in skeleton.structs where structDefinition.resolvedJSNamespace == nil {
                data.topLevelDtsTypeLines.append(
                    contentsOf: renderExportedStructInterface(structDefinition)
                )
            }

            // Process functions
            for function in skeleton.functions {
                if function.namespace == nil {
                    var (js, dts) = try renderExportedFunction(function: function)
                    js[0] = "\(function.resolvedJSName): " + js[0]
                    js[js.count - 1] += ","
                    data.exportsLines.append(contentsOf: js)
                    data.dtsExportLines.append(contentsOf: dts)
                }
            }

            for entry in enumExportEntries {
                data.exportsLines.append(contentsOf: entry.js)
                data.dtsExportLines.append(contentsOf: entry.dts)
            }
        }

        // Process imported skeletons
        for unified in skeletons {
            guard let imported = unified.imported else { continue }
            let importObjectBuilder = ImportObjectBuilder(moduleName: unified.moduleName)
            for fileSkeleton in imported.children {
                for getter in fileSkeleton.globalGetters {
                    if getter.from == nil {
                        data.needsImportsObject = true
                    }
                    try renderImportedGlobalGetter(importObjectBuilder: importObjectBuilder, getter: getter)
                }
                for function in fileSkeleton.functions {
                    if function.from == nil {
                        data.needsImportsObject = true
                    }
                    try renderImportedFunction(importObjectBuilder: importObjectBuilder, function: function)
                }
                for type in fileSkeleton.types {
                    // Matches the condition rendering the type into the `getImports` result
                    // type: both its constructor and its static methods are looked up there.
                    if type.from == nil, type.constructor != nil || !type.staticMethods.isEmpty {
                        data.needsImportsObject = true
                    }
                    try renderImportedType(importObjectBuilder: importObjectBuilder, type: type)
                }
            }
            data.importObjectBuilders.append(importObjectBuilder)
        }

        for unified in skeletons {
            guard let skeleton = unified.exported else { continue }
            let moduleName = unified.moduleName
            if !skeleton.protocols.isEmpty {
                let importObjectBuilder: ImportObjectBuilder
                if let existingBuilder = data.importObjectBuilders.first(where: { $0.moduleName == moduleName }
                ) {
                    importObjectBuilder = existingBuilder
                } else {
                    importObjectBuilder = ImportObjectBuilder(moduleName: moduleName)
                    data.importObjectBuilders.append(importObjectBuilder)
                }

                for proto in skeleton.protocols {
                    for property in proto.properties {
                        try renderProtocolProperty(
                            importObjectBuilder: importObjectBuilder,
                            protocol: proto,
                            property: property
                        )
                    }
                    for method in proto.methods {
                        try renderProtocolMethod(
                            importObjectBuilder: importObjectBuilder,
                            protocol: proto,
                            method: method
                        )
                    }
                }
            }
        }

        return data
    }

    /// Emits `decodeString`, including small-string helpers used only by it.
    ///
    /// The wasm32 12-byte Swift `String` layout is a standard-library
    /// implementation detail, not a stable ABI. Small strings (`word2 & 0x2000`)
    /// store up to 8 UTF-8 bytes inline. Large strings store the UTF-8 count in
    /// `word0` and a variant/object pointer in `word1`; UTF-8 starts at
    /// `word1 + nativeBias` (20 on 32-bit). Immortal large strings
    /// (`word2 & 0x8000`) are cached by a 53-bit `ptr + len * 2**32` key when
    /// `len < 2**21`; longer immortals skip the cache.
    private func emitDecodeString(_ printer: CodeFragmentPrinter) {
        printer.write(
            multilineString: """
                \(JSGlueVariableScope.reservedDecodeString) = (() => {
                    const byteAt = (word0, word1, byteIndex) =>
                        byteIndex < 4
                            ? (word0 >>> (byteIndex * 8)) & 255
                            : (word1 >>> ((byteIndex - 4) * 8)) & 255;
                    // Valid small Swift strings need at most eight UTF-16 code units.
                    const decodeSmallUTF8 = (word0, word1, count) => {
                        if (count > 8) {
                            throw new Error(`Unsupported Swift inline String length: ${count} UTF-8 bytes (maximum 8). The Swift String layout may have changed; update JavaScriptKit and regenerate BridgeJS glue.`);
                        }
                        let byteIndex = 0,
                            unitCount = 0,
                            u0 = 0,
                            u1 = 0,
                            u2 = 0,
                            u3 = 0,
                            u4 = 0,
                            u5 = 0,
                            u6 = 0,
                            u7 = 0;
                        while (byteIndex < count) {
                            const b0 = byteAt(word0, word1, byteIndex++);
                            let codePoint;
                            if (b0 < 128) codePoint = b0;
                            else if (b0 < 224) codePoint = ((b0 & 31) << 6) | (byteAt(word0, word1, byteIndex++) & 63);
                            else if (b0 < 240) {
                                const b1 = byteAt(word0, word1, byteIndex++),
                                    b2 = byteAt(word0, word1, byteIndex++);
                                codePoint = ((b0 & 15) << 12) | ((b1 & 63) << 6) | (b2 & 63);
                            } else {
                                const b1 = byteAt(word0, word1, byteIndex++),
                                    b2 = byteAt(word0, word1, byteIndex++),
                                    b3 = byteAt(word0, word1, byteIndex++);
                                codePoint = ((b0 & 7) << 18) | ((b1 & 63) << 12) | ((b2 & 63) << 6) | (b3 & 63);
                            }
                            const supplementary = codePoint > 0xffff;
                            const codeUnit = supplementary
                                ? 0xd800 + ((codePoint - 0x10000) >>> 10)
                                : codePoint;
                            switch (unitCount++) {
                                case 0:
                                    u0 = codeUnit;
                                    break;
                                case 1:
                                    u1 = codeUnit;
                                    break;
                                case 2:
                                    u2 = codeUnit;
                                    break;
                                case 3:
                                    u3 = codeUnit;
                                    break;
                                case 4:
                                    u4 = codeUnit;
                                    break;
                                case 5:
                                    u5 = codeUnit;
                                    break;
                                case 6:
                                    u6 = codeUnit;
                                    break;
                                case 7:
                                    u7 = codeUnit;
                                    break;
                            }
                            if (supplementary) {
                                const lowSurrogate = 0xdc00 + ((codePoint - 0x10000) & 1023);
                                switch (unitCount++) {
                                    case 0:
                                        u0 = lowSurrogate;
                                        break;
                                    case 1:
                                        u1 = lowSurrogate;
                                        break;
                                    case 2:
                                        u2 = lowSurrogate;
                                        break;
                                    case 3:
                                        u3 = lowSurrogate;
                                        break;
                                    case 4:
                                        u4 = lowSurrogate;
                                        break;
                                    case 5:
                                        u5 = lowSurrogate;
                                        break;
                                    case 6:
                                        u6 = lowSurrogate;
                                        break;
                                    case 7:
                                        u7 = lowSurrogate;
                                        break;
                                }
                            }
                        }
                        switch (unitCount) {
                            case 0:
                                return "";
                            case 1:
                                return String.fromCharCode(u0);
                            case 2:
                                return String.fromCharCode(u0, u1);
                            case 3:
                                return String.fromCharCode(u0, u1, u2);
                            case 4:
                                return String.fromCharCode(u0, u1, u2, u3);
                            case 5:
                                return String.fromCharCode(u0, u1, u2, u3, u4);
                            case 6:
                                return String.fromCharCode(u0, u1, u2, u3, u4, u5);
                            case 7:
                                return String.fromCharCode(u0, u1, u2, u3, u4, u5, u6);
                            case 8:
                                return String.fromCharCode(u0, u1, u2, u3, u4, u5, u6, u7);
                        }
                    };
                    const decodeSmall = (word0, word1, word2) => {
                        const count = (word2 >>> 8) & 0x0f;
                        if ((word2 & 0x4000 /* ASCII */) === 0) return decodeSmallUTF8(word0, word1, count);
                        const char = String.fromCharCode;
                        switch (count) {
                            case 0: return "";
                            case 1: return char(word0 & 0xff);
                            case 2: return char(word0 & 0xff, (word0 >>> 8) & 0xff);
                            case 3: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff);
                            case 4: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24);
                            case 5: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24, word1 & 0xff);
                            case 6: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24, word1 & 0xff, (word1 >>> 8) & 0xff);
                            case 7: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24, word1 & 0xff, (word1 >>> 8) & 0xff, (word1 >>> 16) & 0xff);
                            case 8: return char(word0 & 0xff, (word0 >>> 8) & 0xff, (word0 >>> 16) & 0xff, word0 >>> 24, word1 & 0xff, (word1 >>> 8) & 0xff, (word1 >>> 16) & 0xff, word1 >>> 24);
                            default:
                                throw new Error(`Unsupported Swift inline String length: ${count} UTF-8 bytes (maximum 8). The Swift String layout may have changed; update JavaScriptKit and regenerate BridgeJS glue.`);
                        }
                    };
                    return (word0, word1, word2) => {
                        if (word2 & 0x2000 /* small */) return decodeSmall(word0, word1, word2);
                        const ptr = (word1 + 20 /* nativeBias */) >>> 0;
                        const len = word0 >>> 0;
                        if ((word2 & 0x8000 /* immortal */) === 0 || len >= 0x200000 /* 2^21 Number key */) return \(JSGlueVariableScope.reservedDecodeUTF8)(ptr, len);
                        const key = ptr + len * 0x100000000;
                        const cached = \(JSGlueVariableScope.reservedImmortalStrings).get(key);
                        if (cached !== undefined) return cached;
                        const value = \(JSGlueVariableScope.reservedDecodeUTF8)(ptr, len);
                        \(JSGlueVariableScope.reservedImmortalStrings).set(key, value);
                        return value;
                    };
                })();
                """
        )
    }

    private func generateVariableDeclarations() -> [String] {
        var declarations: [String] = [
            "let \(JSGlueVariableScope.reservedInstance);",
            "let \(JSGlueVariableScope.reservedMemory);",
            "let \(JSGlueVariableScope.reservedSetException);",
            "let \(JSGlueVariableScope.reservedDecodeString);",
            "let \(JSGlueVariableScope.reservedDecodeUTF8);",
            "const \(JSGlueVariableScope.reservedImmortalStrings) = new Map();",
            "const \(JSGlueVariableScope.reservedTextDecoder) = new TextDecoder(\"utf-8\", { ignoreBOM: true });",
            "const \(JSGlueVariableScope.reservedTextEncoder) = new TextEncoder(\"utf-8\");",
            "let \(JSGlueVariableScope.reservedStorageToReturnString);",
            "let \(JSGlueVariableScope.reservedStorageToReturnBytes);",
            "let \(JSGlueVariableScope.reservedStorageToReturnException);",
            "let \(JSGlueVariableScope.reservedStorageToReturnOptionalBool);",
            "let \(JSGlueVariableScope.reservedStorageToReturnOptionalInt);",
            "let \(JSGlueVariableScope.reservedStorageToReturnOptionalFloat);",
            "let \(JSGlueVariableScope.reservedStorageToReturnOptionalDouble);",
            "let \(JSGlueVariableScope.reservedStorageToReturnOptionalHeapObject);",
            "let \(JSGlueVariableScope.reservedStringStack) = [];",
            "let \(JSGlueVariableScope.reservedI32Stack) = [];",
            "let \(JSGlueVariableScope.reservedI64Stack) = [];",
            "let \(JSGlueVariableScope.reservedF32Stack) = [];",
            "let \(JSGlueVariableScope.reservedF64Stack) = [];",
            "let \(JSGlueVariableScope.reservedPointerStack) = [];",
            "let \(JSGlueVariableScope.reservedTaStack) = [];",
            "const \(JSGlueVariableScope.reservedEnumHelpers) = {};",
            "const \(JSGlueVariableScope.reservedStructHelpers) = {};",
        ]
        if hasGenerics {
            declarations.append("const \(JSGlueVariableScope.reservedCodecByTypeId) = new Map();")
            declarations.append("let __bjs_typeHandlesRegistered = false;")
            declarations.append("function __bjs_registerTypeHandles() {")
            declarations.append("    if (__bjs_typeHandlesRegistered) {")
            declarations.append("        return;")
            declarations.append("    }")
            declarations.append("    __bjs_typeHandlesRegistered = true;")
            declarations.append(
                "    \(JSGlueVariableScope.reservedInstance).exports[\"\(ABINameGenerator.coreTypeRegistrationFunctionName)\"]();"
            )
            for skeleton in skeletons {
                guard skeleton.typeRegistrationEntries != nil else { continue }
                let name = ABINameGenerator.typeRegistrationFunctionName(moduleName: skeleton.moduleName)
                declarations.append("    \(JSGlueVariableScope.reservedInstance).exports[\"\(name)\"]();")
            }
            declarations.append("}")
            declarations.append(contentsOf: GenericJSCodegen.runtimeHelperDeclarations())
        }
        declarations.append(contentsOf: [
            "",
            "let _exports = null;",
            "let bjs = null;",
        ])
        return declarations
    }

    /// JS const (in the import glue scope) holding the `Symbol` under which a promise's
    /// resolve/reject settlers are stashed.
    private static let promiseSettlersSymbol = "__bjs_promiseSettlers"

    /// Defines a `bjs[...]` settlement handler that lifts `(promise, value)` and calls the
    /// promise's stashed `resolve` / `reject` settler.
    private func definePromiseSettleHandler(
        externName: String,
        valueType: BridgeType,
        settle: String,
        into bjsImports: inout BJSImportDefinitions
    ) {
        bjsImports.define(externName) { printer in
            printer.write(lines: try renderPromiseSettleHandler(valueType: valueType, settle: settle))
        }
    }

    private func renderPromiseSettleHandler(valueType: BridgeType, settle: String) throws -> [String] {
        let builder = ImportedThunkBuilder(
            effects: Effects(isAsync: false, isThrows: true),
            returnType: .void,
            intrinsicRegistry: intrinsicRegistry
        )
        try builder.liftParameter(param: Parameter(label: nil, name: "promise", type: .jsObject(nil)))
        // `Void` can't cross the bridge as a parameter, so the void resolve settles with `undefined`.
        let valueArg: String
        if valueType == .void {
            valueArg = ""
        } else {
            try builder.liftParameter(param: Parameter(label: nil, name: "value", type: valueType))
            valueArg = builder.parameterForwardings[1]
        }
        builder.body.write(
            "\(builder.parameterForwardings[0])[\(Self.promiseSettlersSymbol)].\(settle)(\(valueArg));"
        )
        return builder.renderFunction(name: nil)
    }

    private func makeCodecPrintContext(printer: CodeFragmentPrinter) -> IntrinsicJSFragment.PrintCodeContext {
        IntrinsicJSFragment.PrintCodeContext(
            scope: JSGlueVariableScope(intrinsicRegistry: intrinsicRegistry),
            printer: printer,
            hasDirectAccessToSwiftClass: false,
        )
    }

    private func genericCodecReference(type: BridgeType, into printer: CodeFragmentPrinter) throws -> String {
        try ContainerCodecJS.codecExpression(for: type, context: makeCodecPrintContext(printer: printer))
    }

    private func writeTypeHandleRegistrationBody(into printer: CodeFragmentPrinter) {
        printer.write(
            "const typeIds = new Int32Array(\(JSGlueVariableScope.reservedMemory).buffer, base >>> 0, count >>> 0);"
        )
        printer.write("for (let i = 0; i < count; i++) {")
        printer.indent {
            printer.write("\(JSGlueVariableScope.reservedCodecByTypeId).set(typeIds[i], codecs[i]);")
        }
        printer.write("}")
    }

    private func defineCoreTypeRegistrationHook(into bjsImports: inout BJSImportDefinitions) {
        let hookName = ABINameGenerator.coreTypeRegistrationFunctionName
        guard hasGenerics else {
            bjsImports.define(hookName) { $0.write("function() {};") }
            return
        }
        bjsImports.define(hookName) { printer in
            try renderCoreTypeRegistrationHook(into: printer)
        }
    }

    private func renderCoreTypeRegistrationHook(into printer: CodeFragmentPrinter) throws {
        try ContainerCodecJS.registerPrimitiveCodecs(context: makeCodecPrintContext(printer: printer))
        printer.write("function(base, count) {")
        printer.indent {
            printer.write("const codecs = [")
            printer.indent {
                for primitive in BridgeType.genericBridgeablePrimitives {
                    printer.write("\(JSGlueVariableScope.reservedPrimitiveCodecs).\(primitive.token),")
                }
            }
            printer.write("];")
            writeTypeHandleRegistrationBody(into: printer)
        }
        printer.write("}")
    }

    private func generateTypeRegistrationHooks(into bjsImports: inout BJSImportDefinitions) {
        defineCoreTypeRegistrationHook(into: &bjsImports)
        for skeleton in skeletons {
            guard let moduleEntries = skeleton.typeRegistrationEntries else { continue }
            let hookName = ABINameGenerator.typeRegistrationFunctionName(moduleName: skeleton.moduleName)
            guard hasGenerics else {
                bjsImports.define(hookName) { $0.write("function() {};") }
                continue
            }
            bjsImports.define(hookName) { printer in
                printer.write("function(base, count) {")
                try printer.indent {
                    let codecNames = try moduleEntries.map {
                        try genericCodecReference(type: $0.bridgeType, into: printer)
                    }
                    printer.write("const codecs = [")
                    printer.indent {
                        for name in codecNames {
                            printer.write("\(name),")
                        }
                    }
                    printer.write("];")
                    writeTypeHandleRegistrationBody(into: printer)
                }
                printer.write("}")
            }
        }
    }

    private func generateAddImports(needsImportsObject: Bool) throws -> CodeFragmentPrinter {
        let printer = CodeFragmentPrinter()
        let allStructs = skeletons.flatMap { unified in
            (unified.exported?.structs ?? []).map { (moduleName: unified.moduleName, structDef: $0) }
        }
        printer.write("return {")
        try printer.indent {
            printer.write(lines: [
                "/**",
                " * @param {WebAssembly.Imports} importObject",
                " */",
                "addImports: (importObject, importsContext) => {",
            ])

            try printer.indent {
                printer.write(lines: [
                    "bjs = {};",
                    "importObject[\"bjs\"] = bjs;",
                ])
                if needsImportsObject {
                    printer.write(lines: [
                        "const imports = options.getImports(importsContext);"
                    ])
                }
                var bjsImports = BJSImportDefinitions()
                bjsImports.define("swift_js_return_string") { printer in
                    printer.write("function(word0, word1, word2) {")
                    printer.indent {
                        printer.write(
                            "\(JSGlueVariableScope.reservedStorageToReturnString) = \(JSGlueVariableScope.reservedDecodeString)(word0, word1, word2);"
                        )
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_init_memory") { printer in
                    printer.write("function(sourceId, bytesPtr) {")
                    printer.indent {
                        printer.write(
                            "const source = \(JSGlueVariableScope.reservedSwift).\(JSGlueVariableScope.reservedMemory).getObject(sourceId);"
                        )
                        printer.write(
                            "\(JSGlueVariableScope.reservedSwift).\(JSGlueVariableScope.reservedMemory).release(sourceId);"
                        )
                        printer.write(
                            "const bytes = new Uint8Array(\(JSGlueVariableScope.reservedMemory).buffer, bytesPtr >>> 0);"
                        )
                        printer.write("bytes.set(source);")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_make_js_string") { printer in
                    printer.write("function(word0, word1, word2) {")
                    printer.indent {
                        printer.write(
                            "return \(JSGlueVariableScope.reservedSwift).\(JSGlueVariableScope.reservedMemory).retain(\(JSGlueVariableScope.reservedDecodeString)(word0, word1, word2));"
                        )
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_init_memory_with_result") { printer in
                    printer.write("function(ptr, len) {")
                    printer.indent {
                        printer.write(
                            "const target = new Uint8Array(\(JSGlueVariableScope.reservedMemory).buffer, ptr >>> 0, len >>> 0);"
                        )
                        printer.write("target.set(\(JSGlueVariableScope.reservedStorageToReturnBytes));")
                        printer.write("\(JSGlueVariableScope.reservedStorageToReturnBytes) = undefined;")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_throw") { printer in
                    printer.write("function(id) {")
                    printer.indent {
                        printer.write(
                            "\(JSGlueVariableScope.reservedStorageToReturnException) = \(JSGlueVariableScope.reservedSwift).\(JSGlueVariableScope.reservedMemory).retainByRef(id);"
                        )
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_retain") { printer in
                    printer.write("function(id) {")
                    printer.indent {
                        printer.write(
                            "return \(JSGlueVariableScope.reservedSwift).\(JSGlueVariableScope.reservedMemory).retainByRef(id);"
                        )
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_release") { printer in
                    printer.write("function(id) {")
                    printer.indent {
                        printer.write("\(JSGlueVariableScope.reservedSwift).memory.release(id);")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_push_i32") { printer in
                    printer.write("function(v) {")
                    printer.indent {
                        printer.write("\(JSGlueVariableScope.reservedI32Stack).push(v | 0);")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_push_f32") { printer in
                    printer.write("function(v) {")
                    printer.indent {
                        printer.write("\(JSGlueVariableScope.reservedF32Stack).push(Math.fround(v));")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_push_f64") { printer in
                    printer.write("function(v) {")
                    printer.indent {
                        printer.write("\(JSGlueVariableScope.reservedF64Stack).push(v);")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_push_string") { printer in
                    printer.write("function(word0, word1, word2) {")
                    printer.indent {
                        printer.write(
                            "const value = \(JSGlueVariableScope.reservedDecodeString)(word0, word1, word2);"
                        )
                        printer.write("\(JSGlueVariableScope.reservedStringStack).push(value);")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_pop_i32") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("return \(JSGlueVariableScope.reservedI32Stack).pop();")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_pop_f32") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("return \(JSGlueVariableScope.reservedF32Stack).pop();")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_pop_f64") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("return \(JSGlueVariableScope.reservedF64Stack).pop();")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_push_pointer") { printer in
                    printer.write("function(pointer) {")
                    printer.indent {
                        printer.write("\(JSGlueVariableScope.reservedPointerStack).push(pointer);")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_pop_pointer") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("return \(JSGlueVariableScope.reservedPointerStack).pop();")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_push_i64") { printer in
                    printer.write("function(v) {")
                    printer.indent {
                        printer.write("\(JSGlueVariableScope.reservedI64Stack).push(v);")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_pop_i64") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("return \(JSGlueVariableScope.reservedI64Stack).pop();")
                    }
                    printer.write("}")
                }
                // Typed array constructors indexed by kind (must match _BridgedNumericArrayKind)
                bjsImports.write(
                    "const taCtors = [Int8Array, Uint8Array, Int16Array, Uint16Array, Int32Array, Uint32Array, Float32Array, Float64Array];"
                )
                bjsImports.define("swift_js_push_typed_array") { printer in
                    printer.write("function(kind, ptr, count) {")
                    printer.indent {
                        printer.write("const Ctor = taCtors[kind];")
                        printer.write("const byteLen = count * Ctor.BYTES_PER_ELEMENT;")
                        printer.write("const start = ptr >>> 0;")
                        // slice() copies the bytes into a new ArrayBuffer that is properly aligned
                        printer.write(
                            "const copy = \(JSGlueVariableScope.reservedMemory).buffer.slice(start, start + byteLen);"
                        )
                        printer.write("\(JSGlueVariableScope.reservedTaStack).push(Array.from(new Ctor(copy)));")
                    }
                    printer.write("}")
                }
                if !allStructs.isEmpty {
                    for (moduleName, structDef) in allStructs {
                        let key = HelperNaming.type(module: moduleName, swiftName: structDef.swiftCallName)
                        bjsImports.define("swift_js_struct_lower_\(structDef.abiName)") { printer in
                            printer.write("function(objectId) {")
                            printer.indent {
                                printer.write(
                                    "\(JSGlueVariableScope.reservedStructHelpers).\(key).lower(\(JSGlueVariableScope.reservedSwift).memory.getObject(objectId));"
                                )
                            }
                            printer.write("}")
                        }

                        bjsImports.define("swift_js_struct_lift_\(structDef.abiName)") { printer in
                            printer.write("function() {")
                            printer.indent {
                                printer.write(
                                    "const value = \(JSGlueVariableScope.reservedStructHelpers).\(key).lift();"
                                )
                                printer.write("return \(JSGlueVariableScope.reservedSwift).memory.retain(value);")
                            }
                            printer.write("}")
                        }
                    }
                }
                generateTypeRegistrationHooks(into: &bjsImports)

                // Emitted whenever the wasm imports it, which the runtime's `_bjs_makePromise` does.
                // The settlers are stored under a Symbol to avoid clashing with promise fields.
                bjsImports.write("const \(Self.promiseSettlersSymbol) = Symbol(\"JavaScriptKit.promiseSettlers\");")
                bjsImports.define("swift_js_make_promise") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("let resolve, reject;")
                        printer.write("const promise = new Promise((res, rej) => { resolve = res; reject = rej; });")
                        printer.write("promise[\(Self.promiseSettlersSymbol)] = { resolve, reject };")
                        printer.write(
                            "return \(JSGlueVariableScope.reservedSwift).\(JSGlueVariableScope.reservedMemory).retain(promise);"
                        )
                    }
                    printer.write("}")
                }
                for skeleton in skeletons {
                    guard let exported = skeleton.exported else { continue }
                    let asyncResolveTypes = exported.asyncPromiseResolveReturnTypes
                    guard !asyncResolveTypes.isEmpty else { continue }
                    for type in asyncResolveTypes {
                        definePromiseSettleHandler(
                            externName: "promise_resolve_\(skeleton.moduleName)_\(type.mangleTypeName)",
                            valueType: type,
                            settle: "resolve",
                            into: &bjsImports
                        )
                    }
                    definePromiseSettleHandler(
                        externName: "promise_reject_\(skeleton.moduleName)",
                        valueType: .jsValue,
                        settle: "reject",
                        into: &bjsImports
                    )
                }

                bjsImports.define("swift_js_return_optional_bool") { printer in
                    printer.write("function(isSome, value) {")
                    printer.indent {
                        printer.write("if (isSome === 0) {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalBool) = null;")
                        }
                        printer.write("} else {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalBool) = value !== 0;")
                        }
                        printer.write("}")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_return_optional_int") { printer in
                    printer.write("function(isSome, value) {")
                    printer.indent {
                        printer.write("if (isSome === 0) {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalInt) = null;")
                        }
                        printer.write("} else {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalInt) = value | 0;")
                        }
                        printer.write("}")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_return_optional_float") { printer in
                    printer.write("function(isSome, value) {")
                    printer.indent {
                        printer.write("if (isSome === 0) {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalFloat) = null;")
                        }
                        printer.write("} else {")
                        printer.indent {
                            printer.write(
                                "\(JSGlueVariableScope.reservedStorageToReturnOptionalFloat) = Math.fround(value);"
                            )
                        }
                        printer.write("}")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_return_optional_double") { printer in
                    printer.write("function(isSome, value) {")
                    printer.indent {
                        printer.write("if (isSome === 0) {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalDouble) = null;")
                        }
                        printer.write("} else {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalDouble) = value;")
                        }
                        printer.write("}")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_return_optional_string") { printer in
                    printer.write("function(isSome, word0, word1, word2) {")
                    printer.indent {
                        printer.write("if (isSome === 0) {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnString) = null;")
                        }
                        printer.write("} else {")
                        printer.indent {
                            printer.write(lines: [
                                "\(JSGlueVariableScope.reservedStorageToReturnString) = \(JSGlueVariableScope.reservedDecodeString)(word0, word1, word2);"
                            ])
                        }
                        printer.write("}")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_return_optional_object") { printer in
                    printer.write("function(isSome, objectId) {")
                    printer.indent {
                        printer.write("if (isSome === 0) {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnString) = null;")
                        }
                        printer.write("} else {")
                        printer.indent {
                            printer.write(
                                "\(JSGlueVariableScope.reservedStorageToReturnString) = \(JSGlueVariableScope.reservedSwift).memory.getObject(objectId);"
                            )
                        }
                        printer.write("}")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_return_optional_heap_object") { printer in
                    printer.write("function(isSome, pointer) {")
                    printer.indent {
                        printer.write("if (isSome === 0) {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalHeapObject) = null;")
                        }
                        printer.write("} else {")
                        printer.indent {
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalHeapObject) = pointer;")
                        }
                        printer.write("}")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_get_optional_int_presence") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write(
                            "return \(JSGlueVariableScope.reservedStorageToReturnOptionalInt) != null ? 1 : 0;"
                        )
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_get_optional_int_value") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("const value = \(JSGlueVariableScope.reservedStorageToReturnOptionalInt);")
                        printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalInt) = undefined;")
                        printer.write("return value;")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_get_optional_string") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("const str = \(JSGlueVariableScope.reservedStorageToReturnString);")
                        printer.write("\(JSGlueVariableScope.reservedStorageToReturnString) = undefined;")
                        printer.write("if (str == null) {")
                        printer.indent {
                            printer.write("return -1;")
                        }
                        printer.write("} else {")
                        printer.indent {
                            printer.write("const bytes = \(JSGlueVariableScope.reservedTextEncoder).encode(str);")
                            printer.write("\(JSGlueVariableScope.reservedStorageToReturnBytes) = bytes;")
                            printer.write("return bytes.length;")
                        }
                        printer.write("}")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_get_optional_float_presence") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write(
                            "return \(JSGlueVariableScope.reservedStorageToReturnOptionalFloat) != null ? 1 : 0;"
                        )
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_get_optional_float_value") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("const value = \(JSGlueVariableScope.reservedStorageToReturnOptionalFloat);")
                        printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalFloat) = undefined;")
                        printer.write("return value;")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_get_optional_double_presence") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write(
                            "return \(JSGlueVariableScope.reservedStorageToReturnOptionalDouble) != null ? 1 : 0;"
                        )
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_get_optional_double_value") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write("const value = \(JSGlueVariableScope.reservedStorageToReturnOptionalDouble);")
                        printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalDouble) = undefined;")
                        printer.write("return value;")
                    }
                    printer.write("}")
                }
                bjsImports.define("swift_js_get_optional_heap_object_pointer") { printer in
                    printer.write("function() {")
                    printer.indent {
                        printer.write(
                            "const pointer = \(JSGlueVariableScope.reservedStorageToReturnOptionalHeapObject);"
                        )
                        printer.write("\(JSGlueVariableScope.reservedStorageToReturnOptionalHeapObject) = undefined;")
                        printer.write("return pointer || 0;")
                    }
                    printer.write("}")
                }
                // A no-op swift_js_closure_unregister, emitted whenever the wasm imports it. When closures
                // are used, the real implementation below overrides it.
                bjsImports.define("swift_js_closure_unregister") { $0.write("function(funcRef) {}") }

                for unified in skeletons {
                    let moduleName = unified.moduleName
                    let collector = ClosureSignatureCollectorVisitor(moduleName: moduleName)
                    var walker = BridgeSkeletonWalker(visitor: collector)
                    walker.walk(unified)
                    let closureSignatures = walker.visitor.signatures
                    guard !closureSignatures.isEmpty else { continue }

                    bjsImports.define("swift_js_closure_unregister") { printer in
                        printer.write("function(funcRef) {")
                        printer.indent {
                            printer.write(
                                "const func = \(JSGlueVariableScope.reservedSwift).memory.getObject(funcRef);"
                            )
                            printer.write("func.__unregister();")
                        }
                        printer.write("}")
                    }

                    for signature in closureSignatures.sorted(by: { $0.mangleName < $1.mangleName }) {
                        bjsImports.define("invoke_js_callback_\(moduleName)_\(signature.mangleName)") { printer in
                            printer.write(lines: try generateInvokeFunction(signature: signature))
                        }

                        let lowerFuncName = "lower_closure_\(moduleName)_\(signature.mangleName)"
                        bjsImports.define("make_swift_closure_\(moduleName)_\(signature.mangleName)") { printer in
                            registerSwiftClosureHelpers()
                            printer.write("function(boxPtr, file, line) {")
                            try printer.indent {
                                let lowerLines = try generateLowerClosureFunction(
                                    signature: signature,
                                    functionName: lowerFuncName
                                )
                                printer.write(lines: lowerLines)
                                printer.write(
                                    "return \(JSGlueVariableScope.reservedMakeSwiftClosure)(boxPtr, file, line, \(lowerFuncName));"
                                )
                            }
                            printer.write("}")
                        }
                    }
                }

                printer.write(lines: try bjsImports.render(registry: intrinsicRegistry))
            }
        }

        return printer
    }

    /// Registers the helpers that `make_swift_closure_*` imports wrap Swift closures with.
    private func registerSwiftClosureHelpers() {
        intrinsicRegistry.register(name: "swiftClosureHelpers") { helperPrinter in
            helperPrinter.write(
                "const \(JSGlueVariableScope.reservedSwiftClosureRegistry) = (typeof FinalizationRegistry === \"undefined\") ? { register: () => {}, unregister: () => {} } : new FinalizationRegistry((state) => {"
            )
            helperPrinter.indent {
                helperPrinter.write("if (state.unregistered) { return; }")
                helperPrinter.write(
                    "\(JSGlueVariableScope.reservedInstance)?.exports?.bjs_release_swift_closure(state.pointer);"
                )
            }
            helperPrinter.write("});")
            helperPrinter.write(
                "const \(JSGlueVariableScope.reservedMakeSwiftClosure) = (pointer, file, line, func) => {"
            )
            helperPrinter.indent {
                helperPrinter.write(
                    "const state = { pointer, file, line, unregistered: false };"
                )
                helperPrinter.write("const real = (...args) => {")
                helperPrinter.indent {
                    helperPrinter.write("if (state.unregistered) {")
                    helperPrinter.indent {
                        helperPrinter.write(
                            "const bytes = new Uint8Array(\(JSGlueVariableScope.reservedMemory).buffer, state.file >>> 0);"
                        )
                        helperPrinter.write("let length = 0;")
                        helperPrinter.write("while (bytes[length] !== 0) { length += 1; }")
                        helperPrinter.write(
                            "const fileID = \(JSGlueVariableScope.reservedDecodeUTF8)(state.file, length);"
                        )
                        helperPrinter.write(
                            "throw new Error(`Attempted to call a released JSTypedClosure created at ${fileID}:${state.line}`);"
                        )
                    }
                    helperPrinter.write("}")
                    helperPrinter.write("return func(...args);")
                }
                helperPrinter.write("};")
                helperPrinter.write(
                    "real.__unregister = () => {"
                )
                helperPrinter.indent {
                    helperPrinter.write(
                        "if (state.unregistered) { return; }"
                    )
                    helperPrinter.write("state.unregistered = true;")
                    helperPrinter.write(
                        "\(JSGlueVariableScope.reservedSwiftClosureRegistry).unregister(state);"
                    )
                }
                helperPrinter.write("};")
                helperPrinter.write(
                    "\(JSGlueVariableScope.reservedSwiftClosureRegistry).register(real, state, state);"
                )
                helperPrinter.write("return \(JSGlueVariableScope.reservedSwift).memory.retain(real);")
            }
            helperPrinter.write("};")
        }
    }

    private func generateInvokeFunction(signature: ClosureSignature) throws -> [String] {
        let thunkBuilder = ImportedThunkBuilder(
            effects: Effects(isAsync: signature.isAsync, isThrows: signature.isThrows),
            returnType: signature.returnType,
            context: .exportSwift,
            intrinsicRegistry: intrinsicRegistry
        )
        thunkBuilder.parameterNames.append("callbackId")
        thunkBuilder.body.write("const callback = \(JSGlueVariableScope.reservedSwift).memory.getObject(callbackId);")

        for (index, paramType) in signature.parameters.enumerated() {
            let paramName = "param\(index)"
            try thunkBuilder.liftParameter(param: Parameter(label: nil, name: paramName, type: paramType))
        }

        try thunkBuilder.call(calleeExpr: "callback")

        return thunkBuilder.renderFunction(name: nil)
    }

    /// Generates a lower_closure_* function that wraps a Swift closure for JavaScript
    private func generateLowerClosureFunction(
        signature: ClosureSignature,
        functionName: String
    ) throws -> [String] {
        let printer = CodeFragmentPrinter()
        let builder = ExportedThunkBuilder(
            effects: Effects(isAsync: signature.isAsync, isThrows: signature.isAsync ? signature.isThrows : true),
            hasDirectAccessToSwiftClass: false,
            intrinsicRegistry: intrinsicRegistry
        )
        builder.parameterForwardings.append("boxPtr")

        printer.write(
            "const \(functionName) = function(\(signature.parameters.indices.map { "param\($0)" }.joined(separator: ", "))) {"
        )
        try printer.indent {
            // Lower parameters using shared thunk builder
            for (index, paramType) in signature.parameters.enumerated() {
                let paramName = "param\(index)"
                try builder.lowerParameter(param: Parameter(label: nil, name: paramName, type: paramType))
            }

            let invokeCall =
                "invoke_swift_closure_\(signature.moduleName)_\(signature.mangleName)"
            let returnExpr = try builder.call(abiName: invokeCall, returnType: signature.returnType)
            builder.renderFunctionBody(into: printer, returnExpr: returnExpr)
        }
        printer.write("};")

        return printer.lines
    }

    private func generateTypeScript(data: LinkData) -> String {
        let header = """
            // NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
            // DO NOT EDIT.
            //
            // To update this file, just rebuild your project or run
            // `swift package bridge-js`.
            """
        let printer = CodeFragmentPrinter(header: header)
        printer.nextLine()

        let exportedSkeletons = skeletons.compactMap(\.exported)

        for skeleton in exportedSkeletons {
            for proto in skeleton.protocols {
                printer.write(lines: renderJSDoc(documentation: proto.documentation, parameters: []))
                let extendsClause =
                    inheritedProtocolTSNames(of: proto, in: exportedSkeletons)
                    .map { " extends \($0.joined(separator: ", "))" } ?? ""
                printer.write("export interface \(proto.resolvedJSName)\(extendsClause) {")
                printer.indent {
                    for method in proto.methods {
                        printer.write(
                            lines: renderJSDoc(documentation: method.documentation, parameters: method.parameters)
                        )
                        printer.write(
                            "\(method.name)\(renderTSSignature(parameters: method.parameters, returnType: method.returnType, effects: method.effects));"
                        )
                    }
                    for property in proto.properties {
                        printer.write(lines: renderJSDoc(documentation: property.documentation, parameters: []))
                        let propertySignature =
                            property.isReadonly
                            ? "readonly \(property.name): \(resolveTypeScriptType(property.type));"
                            : "\(property.name): \(resolveTypeScriptType(property.type));"
                        printer.write(propertySignature)
                    }
                }
                printer.write("}")
                printer.nextLine()
            }
        }

        printer.write(lines: data.topLevelDtsTypeLines)

        // Generate Object types for const-style enums
        for skeleton in exportedSkeletons {
            for enumDefinition in skeleton.enums
            where enumDefinition.enumType != .namespace && enumDefinition.emitStyle != .tsEnum {
                let enumValuesName = enumDefinition.valuesName
                let enumObjectName = enumDefinition.objectTypeName

                // Use fully-qualified path for namespaced enums
                let fullEnumValuesPath: String
                if let namespace = enumDefinition.resolvedJSNamespace, !namespace.isEmpty {
                    fullEnumValuesPath = namespace.joined(separator: ".") + "." + enumValuesName
                } else {
                    fullEnumValuesPath = enumValuesName
                }

                if !enumDefinition.staticMethods.isEmpty || !enumDefinition.staticProperties.isEmpty {
                    printer.write("export type \(enumObjectName) = typeof \(fullEnumValuesPath) & {")
                    printer.indent {
                        for function in enumDefinition.staticMethods {
                            printer.write(
                                lines: renderJSDoc(
                                    documentation: function.documentation,
                                    parameters: function.parameters
                                )
                            )
                            printer.write(
                                "\(function.resolvedJSName)\(renderTSSignature(parameters: function.parameters, returnType: function.returnType, effects: function.effects));"
                            )
                        }
                        for property in enumDefinition.staticProperties {
                            let readonly = property.isReadonly ? "readonly " : ""
                            printer.write(lines: renderJSDoc(documentation: property.documentation, parameters: []))
                            printer.write(
                                "\(readonly)\(property.resolvedJSName): \(resolveTypeScriptType(property.type));"
                            )
                        }
                    }
                    printer.write("};")
                } else {
                    printer.write("export type \(enumObjectName) = typeof \(fullEnumValuesPath);")
                }
                printer.nextLine()
            }
        }

        // Type definitions section (namespace declarations, class definitions, imported types)
        let namespaceDeclarationsLines = namespaceBuilder.namespaceDeclarations(
            exportedSkeletons: exportedSkeletons,
            renderTSSignatureCallback: { parameters, returnType, effects in
                self.renderTSSignature(parameters: parameters, returnType: returnType, effects: effects)
            },
            renderDocCallback: { documentation, parameters in
                self.renderJSDoc(documentation: documentation, parameters: parameters)
            },
            renderStructInterface: { structDef in
                self.renderExportedStructInterface(structDef)
            },
            renderClassDeclaration: { klass in
                self.renderExportedClassDeclaration(klass)
            }
        )
        printer.write(lines: namespaceDeclarationsLines)

        printer.write(lines: data.dtsClassLines)

        // Imported type definitions
        printer.write(lines: generateImportedTypeDefinitions())

        // Exports type
        let hierarchicalExportLines = namespaceBuilder.buildHierarchicalExportsType(
            exportedSkeletons: exportedSkeletons,
            renderClassEntry: { klass in
                self.renderExportedClassExportEntryBody(klass)
            },
            renderStructEntry: { structDef in
                self.renderExportedStructExportEntry(structDef)
            },
            renderFunctionEntry: { function in
                return self.renderJSDoc(documentation: function.documentation, parameters: function.parameters)
                    + [
                        "\(function.resolvedJSName)\(self.renderTSSignature(parameters: function.parameters, returnType: function.returnType, effects: function.effects));"
                    ]
            },
            renderPropertyEntry: { property in
                let readonly = property.isReadonly ? "readonly " : ""
                return self.renderJSDoc(documentation: property.documentation, parameters: [])
                    + ["\(readonly)\(property.resolvedJSName): \(self.resolveTypeScriptType(property.type));"]
            }
        )
        printer.write("export type Exports = {")
        printer.indent {
            // Add non-namespaced items
            printer.write(lines: data.dtsExportLines)
            // Add hierarchical namespaced items
            printer.write(lines: hierarchicalExportLines)
        }
        printer.write("}")

        // Imports type
        printer.write("export type Imports = {")
        printer.indent {
            printer.write(lines: data.importObjectBuilders.flatMap { $0.dtsImportLines })
        }
        printer.write("}")

        // Function signature section
        printer.write("export function createInstantiator(options: {")
        printer.indent {
            printer.write("imports: Imports;")
        }
        printer.write("}, swift: any): Promise<{")
        printer.indent {
            printer.write(lines: [
                "addImports: (importObject: WebAssembly.Imports) => void;",
                "setInstance: (instance: WebAssembly.Instance) => void;",
                "createExports: (instance: WebAssembly.Instance) => Exports;",
            ])
        }
        printer.write("}>;")

        return printer.lines.joined(separator: "\n")
    }

    /// Generates JavaScript output using CodeFragmentPrinter for better maintainability
    private func generateJavaScript(data: LinkData, sharedMemory: Bool) throws -> String {
        let header = """
            // NOTICE: This is auto-generated code by BridgeJS from JavaScriptKit,
            // DO NOT EDIT.
            //
            // To update this file, just rebuild your project or run
            // `swift package bridge-js`.
            """
        let printer = CodeFragmentPrinter(header: header)
        printer.nextLine()

        printer.write(lines: importedModuleRegistry.importLines)
        if !importedModuleRegistry.importLines.isEmpty {
            printer.nextLine()
        }

        printer.write(lines: data.topLevelTypeLines)

        let exportedSkeletons = skeletons.compactMap(\.exported)
        let topLevelNamespaceCode = namespaceBuilder.buildTopLevelNamespaceInitialization(
            exportedSkeletons: exportedSkeletons
        )
        printer.write(lines: topLevelNamespaceCode)

        let propertyAssignments = try generateNamespacePropertyAssignments(
            data: data,
            exportedSkeletons: exportedSkeletons,
            namespaceBuilder: namespaceBuilder
        )

        // Main function declaration
        printer.write("export async function createInstantiator(options, \(JSGlueVariableScope.reservedSwift)) {")

        try printer.indent {
            printer.write(lines: generateVariableDeclarations())

            let bodyPrinter = CodeFragmentPrinter()
            let allStructs = exportedSkeletons.flatMap { $0.structs }
            for (moduleName, structDef) in skeletons.flatMap({ unified in
                (unified.exported?.structs ?? []).map { (unified.moduleName, $0) }
            }) {
                let structPrinter = CodeFragmentPrinter()
                let structScope = JSGlueVariableScope(intrinsicRegistry: intrinsicRegistry)
                let fragment = IntrinsicJSFragment.structHelper(
                    structDefinition: structDef,
                    allStructs: allStructs,
                    moduleName: moduleName
                )
                _ = try fragment.printCode(
                    [],
                    IntrinsicJSFragment.PrintCodeContext(
                        scope: structScope,
                        printer: structPrinter,
                        hasDirectAccessToSwiftClass: false,
                    )
                )
                bodyPrinter.write(lines: structPrinter.lines)
            }

            for (moduleName, enumDef) in skeletons.flatMap({ unified in
                (unified.exported?.enums ?? []).filter { $0.enumType == .associatedValue }
                    .map { (unified.moduleName, $0) }
            }) {
                let enumPrinter = CodeFragmentPrinter()
                let enumScope = JSGlueVariableScope(intrinsicRegistry: intrinsicRegistry)
                let fragment = IntrinsicJSFragment.associatedValueEnumHelperFactory(
                    enumDefinition: enumDef,
                    moduleName: moduleName
                )
                _ = try fragment.printCode(
                    [enumDef.valuesName],
                    IntrinsicJSFragment.PrintCodeContext(
                        scope: enumScope,
                        printer: enumPrinter,
                        hasDirectAccessToSwiftClass: false,
                    )
                )
                bodyPrinter.write(lines: enumPrinter.lines)
            }
            bodyPrinter.nextLine()
            bodyPrinter.write(contentsOf: try generateAddImports(needsImportsObject: data.needsImportsObject))

            if !intrinsicRegistry.isEmpty {
                printer.write(lines: intrinsicRegistry.emitLines())
                printer.nextLine()
            }

            if intrinsicRegistry.hasNamedCodecs {
                printer.write(lines: intrinsicRegistry.emitNamedCodecLines())
                printer.nextLine()
            }

            printer.write(lines: bodyPrinter.lines)
        }
        printer.indent()

        printer.indent {
            printer.indent {
                // Swift class wrappers
                let swiftClassWrappers = renderSwiftClassWrappers()
                printer.write(lines: swiftClassWrappers)

                // Import object builders
                for importBuilder in data.importObjectBuilders {
                    printer.write(lines: importBuilder.importedLines)
                }
            }
            printer.write("},")
        }

        // setInstance method
        printer.indent {
            printer.write("setInstance: (i) => {")
            printer.indent {
                printer.write(lines: [
                    "if (\(JSGlueVariableScope.reservedMemory) !== i.exports.memory) \(JSGlueVariableScope.reservedImmortalStrings).clear();",
                    "\(JSGlueVariableScope.reservedInstance) = i;",
                    "\(JSGlueVariableScope.reservedMemory) = \(JSGlueVariableScope.reservedInstance).exports.memory;",
                ])
                printer.nextLine()
                if sharedMemory {
                    printer.write(
                        "\(JSGlueVariableScope.reservedDecodeUTF8) = (ptr, len) => { const bytes = new Uint8Array(\(JSGlueVariableScope.reservedMemory).buffer, ptr >>> 0, len >>> 0).slice(); return \(JSGlueVariableScope.reservedTextDecoder).decode(bytes); }"
                    )
                } else {
                    printer.write(
                        "\(JSGlueVariableScope.reservedDecodeUTF8) = (ptr, len) => { const bytes = new Uint8Array(\(JSGlueVariableScope.reservedMemory).buffer, ptr >>> 0, len >>> 0); return \(JSGlueVariableScope.reservedTextDecoder).decode(bytes); }"
                    )
                }
                emitDecodeString(printer)
                printer.nextLine()
                // Error handling
                printer.write("\(JSGlueVariableScope.reservedSetException) = (error) => {")
                printer.indent {
                    printer.write(
                        "\(JSGlueVariableScope.reservedInstance).exports._swift_js_exception.value = \(JSGlueVariableScope.reservedSwift).memory.retain(error)"
                    )
                }
                printer.write("}")
            }
            printer.write("},")
        }

        // createExports method
        printer.indent {
            printer.write(lines: [
                "/** @param {WebAssembly.Instance} instance */",
                "createExports: (instance) => {",
            ])
            printer.indent {
                printer.write("const js = \(JSGlueVariableScope.reservedSwift).memory.heap;")

                printer.write(lines: data.classLines)

                // Struct and enum helpers must be initialized AFTER classes are defined (to allow _exports access)
                printer.write(contentsOf: structHelperAssignments())
                printer.write(contentsOf: enumHelperAssignments())
                let namespaceInitCode = namespaceBuilder.buildNamespaceInitialization(
                    exportedSkeletons: exportedSkeletons
                )
                printer.write(lines: namespaceInitCode)

                printer.write(lines: propertyAssignments)
            }
            printer.write("},")
        }
        printer.write("}")
        printer.unindent()
        printer.write("}")

        return printer.lines.joined(separator: "\n")
    }

    /// Links the skeletons into JS glue and TypeScript declarations.
    ///
    /// - Parameters:
    ///   - sharedMemory: Whether the module's memory is shared between threads.
    ///   - usedImports: The imports of the linked `.wasm` module keyed by import module name, if known.
    ///     The JS glue then only implements the imports among them; declarations are unaffected.
    public func link(
        sharedMemory: Bool = false,
        usedImports: [String: Set<String>]? = nil
    ) throws -> (outputJs: String, outputDts: String) {
        intrinsicRegistry.reset()
        intrinsicRegistry.usedImports = usedImports
        importedModuleRegistry.configure(skeletons: skeletons)
        intrinsicRegistry.classPaths = skeletons.reduce(into: [:]) { result, unified in
            for klass in unified.exported?.classes ?? [] {
                result[klass.swiftCallName] = klass.tsPathComponents
            }
        }
        intrinsicRegistry.renamedEnumNames = skeletons.reduce(into: [:]) { result, unified in
            for enumDef in unified.exported?.enums ?? [] where enumDef.resolvedJSName != enumDef.name {
                result[enumDef.swiftCallName] = (value: enumDef.valuesName, type: enumDef.resolvedJSName)
            }
        }
        intrinsicRegistry.typeOwnerModules = collectTypeOwnerModules()
        let data = try collectLinkData()
        let outputJs = try generateJavaScript(data: data, sharedMemory: sharedMemory)
        let outputDts = generateTypeScript(data: data)
        return (outputJs, outputDts)
    }

    private func collectTypeOwnerModules() -> [String: String] {
        var result: [String: String] = [:]
        func record(_ name: String, _ moduleName: String) {
            if result[name] == nil {
                result[name] = moduleName
            }
        }
        for unified in skeletons {
            let moduleName = unified.moduleName
            if let skeleton = unified.exported {
                for structDef in skeleton.structs {
                    record(structDef.name, moduleName)
                    record(structDef.abiName, moduleName)
                    record(structDef.swiftCallName, moduleName)
                }
                for klass in skeleton.classes {
                    record(klass.name, moduleName)
                    record(klass.abiName, moduleName)
                }
                for enumDef in skeleton.enums {
                    record(enumDef.name, moduleName)
                    record(enumDef.abiName, moduleName)
                    record(enumDef.swiftCallName, moduleName)
                }
                for protocolDef in skeleton.protocols {
                    record(protocolDef.name, moduleName)
                }
            }
        }
        return result
    }

    private func enumHelperAssignments() -> CodeFragmentPrinter {
        let printer = CodeFragmentPrinter()

        for unified in skeletons {
            guard let skeleton = unified.exported else { continue }
            for enumDef in skeleton.enums where enumDef.enumType == .associatedValue {
                let key = HelperNaming.type(module: unified.moduleName, swiftName: enumDef.swiftCallName)
                let local = HelperNaming.helperConstant(key)
                printer.write("const \(local) = \(HelperNaming.enumHelperFactory(key))();")
                printer.write("\(JSGlueVariableScope.reservedEnumHelpers).\(key) = \(local);")
                printer.nextLine()
            }
        }

        return printer
    }

    private func structHelperAssignments() -> CodeFragmentPrinter {
        let printer = CodeFragmentPrinter()

        for unified in skeletons {
            guard let skeleton = unified.exported else { continue }
            for structDef in skeleton.structs {
                let key = HelperNaming.type(module: unified.moduleName, swiftName: structDef.swiftCallName)
                let local = HelperNaming.helperConstant(key)
                printer.write("const \(local) = \(HelperNaming.structHelperFactory(key))();")
                printer.write("\(JSGlueVariableScope.reservedStructHelpers).\(key) = \(local);")
                printer.nextLine()
            }
        }

        return printer
    }

    private func renderSwiftClassWrappers() -> [String] {
        var wrapperLines: [String] = []
        var modulesByName: [String: [ExportedClass]] = [:]

        // Group classes by their module name
        for unified in skeletons {
            guard let skeleton = unified.exported else { continue }
            if skeleton.classes.isEmpty { continue }
            let moduleName = unified.moduleName

            if modulesByName[moduleName] == nil {
                modulesByName[moduleName] = []
            }
            modulesByName[moduleName]?.append(contentsOf: skeleton.classes)
        }

        // Generate wrapper functions for each module
        for (moduleName, classes) in modulesByName.sorted(by: { $0.key < $1.key }) {
            let wrappers = classes.sorted(by: { $0.name < $1.name })
                .map { (klass: $0, functionName: "bjs_\($0.abiName)_wrap") }
                .filter { intrinsicRegistry.isUsed(module: moduleName, name: $0.functionName) }
            guard !wrappers.isEmpty else { continue }
            wrapperLines.append("// Wrapper functions for module: \(moduleName)")
            wrapperLines.append("if (!importObject[\"\(moduleName)\"]) {")
            wrapperLines.append("    importObject[\"\(moduleName)\"] = {};")
            wrapperLines.append("}")

            for (klass, wrapperFunctionName) in wrappers {
                let namespacePath = (klass.resolvedJSNamespace ?? []).map { ".\($0)" }.joined()
                let exportsPath =
                    namespacePath.isEmpty
                    ? "_exports['\(klass.resolvedJSName)']" : "_exports\(namespacePath).\(klass.resolvedJSName)"
                wrapperLines.append("importObject[\"\(moduleName)\"][\"\(wrapperFunctionName)\"] = function(pointer) {")
                wrapperLines.append("    const obj = \(exportsPath).__construct(pointer);")
                wrapperLines.append("    return \(JSGlueVariableScope.reservedSwift).memory.retain(obj);")
                wrapperLines.append("};")
            }
        }

        return wrapperLines
    }

    private func generateNamespacePropertyAssignments(
        data: LinkData,
        exportedSkeletons: [ExportedSkeleton],
        namespaceBuilder: NamespaceBuilder
    ) throws -> [String] {
        let printer = CodeFragmentPrinter()

        // Only include enum static assignments for modules with exposeToGlobal
        let hasAnyGlobalExposure = exportedSkeletons.contains { $0.exposeToGlobal }
        if hasAnyGlobalExposure {
            printer.write(lines: data.enumStaticAssignments)
        }

        printer.write("const exports = {")
        try printer.indent {
            printer.write(lines: data.exportsLines.map { "\($0)" })

            let hierarchicalLines = try namespaceBuilder.buildHierarchicalExportsObject(
                exportedSkeletons: exportedSkeletons,
                intrinsicRegistry: intrinsicRegistry,
                renderFunctionImpl: { function in
                    let (js, _) = try self.renderExportedFunction(function: function)
                    return js
                },
                renderStructImpl: { structDef in
                    try self.renderExportedStructJsBody(structDef)
                }
            )
            printer.write(lines: hierarchicalLines)
        }
        printer.write("};")
        printer.write("_exports = exports;")

        let globalThisLines = namespaceBuilder.buildGlobalThisAssignments(exportedSkeletons: exportedSkeletons)
        printer.write(lines: globalThisLines)

        printer.write("return exports;")

        return printer.lines
    }

    private func generateImportedTypeDefinitions() -> [String] {
        let printer = CodeFragmentPrinter()

        for unified in skeletons {
            guard let skeletonSet = unified.imported else { continue }
            for fileSkeleton in skeletonSet.children {
                for type in fileSkeleton.types {
                    printer.write("export interface \(type.name) {")
                    printer.indent()

                    // Add methods
                    for method in type.methods {
                        let methodName = method.resolvedJSName
                        let genericClause = renderGenericClause(method.genericParameters ?? [])
                        let methodSignature =
                            "\(renderTSPropertyName(methodName))\(genericClause)\(renderTSSignature(parameters: method.parameters, returnType: method.returnType, effects: method.effects));"
                        printer.write(methodSignature)
                    }

                    // Add properties from getters
                    var propertyNames = Set<String>()
                    for getter in type.getters {
                        let propertyName = getter.resolvedJSName
                        propertyNames.insert(propertyName)
                        let hasSetter = type.setters.contains { $0.resolvedJSName == propertyName }
                        let propertySignature =
                            hasSetter
                            ? "\(renderTSPropertyName(propertyName)): \(resolveTypeScriptType(getter.type));"
                            : "readonly \(renderTSPropertyName(propertyName)): \(resolveTypeScriptType(getter.type));"
                        printer.write(propertySignature)
                    }
                    // Add setters that don't have corresponding getters
                    for setter in type.setters {
                        let propertyName = setter.resolvedJSName
                        guard !propertyNames.contains(propertyName) else { continue }
                        printer.write("\(renderTSPropertyName(propertyName)): \(resolveTypeScriptType(setter.type));")
                    }

                    printer.unindent()
                    printer.write("}")
                }
            }
        }

        return printer.lines
    }

    class ExportedThunkBuilder {
        var body: CodeFragmentPrinter
        var parameterForwardings: [String] = []

        private var signatureParameters: [(parameter: Parameter, name: String)] = []

        let effects: Effects
        let scope: JSGlueVariableScope
        let context: IntrinsicJSFragment.PrintCodeContext

        init(effects: Effects, hasDirectAccessToSwiftClass: Bool = true, intrinsicRegistry: JSIntrinsicRegistry) {
            self.effects = effects
            self.scope = JSGlueVariableScope(intrinsicRegistry: intrinsicRegistry)
            self.body = CodeFragmentPrinter()
            self.context = IntrinsicJSFragment.PrintCodeContext(
                scope: scope,
                printer: body,
                hasDirectAccessToSwiftClass: hasDirectAccessToSwiftClass,
            )
        }

        init(effects: Effects, context: IntrinsicJSFragment.PrintCodeContext) {
            self.effects = effects
            self.scope = context.scope.makeChildScope()
            self.body = CodeFragmentPrinter()
            self.context = context.with(\.scope, scope).with(\.printer, body)
        }

        func lowerParameter(param: Parameter) throws {
            let loweringFragment = try IntrinsicJSFragment.lowerParameter(type: param.type)
            assert(
                loweringFragment.parameters.count == 1,
                "Lowering fragment should have exactly one parameter to lower"
            )
            let paramName = scope.variable(param.escapedJSIdentifier)
            signatureParameters.append((param, paramName))
            let loweredValues = try loweringFragment.printCode([paramName], context)
            parameterForwardings.append(contentsOf: loweredValues)
        }

        func lowerSelf() {
            parameterForwardings.append("this.pointer")
        }

        var parameterList: String {
            signatureParameters.map { parameter, name in
                guard let defaultValue = parameter.defaultValue else {
                    return name
                }
                let defaultJs = DefaultValueUtils.format(
                    defaultValue,
                    as: .javascript,
                    resolveTypeName: context.defaultValueTypeName
                )
                return "\(name) = \(defaultJs)"
            }.joined(separator: ", ")
        }

        func call(abiName: String, returnType: BridgeType) throws -> String? {
            if effects.isAsync {
                return try _call(abiName: abiName, returnType: .jsObject(nil))
            } else {
                return try _call(abiName: abiName, returnType: returnType)
            }
        }

        private func _call(abiName: String, returnType: BridgeType) throws -> String? {
            let call = "instance.exports.\(abiName)(\(parameterForwardings.joined(separator: ", ")))"
            let liftingFragment = try IntrinsicJSFragment.liftReturn(type: returnType)
            assert(
                liftingFragment.parameters.count <= 1,
                "Lifting fragment should have at most one parameter to lift"
            )
            let fragmentArguments: [String]
            if liftingFragment.parameters.isEmpty {
                body.write("\(call);")
                fragmentArguments = []
            } else {
                let returnVariable = scope.variable("ret")
                body.write("const \(returnVariable) = \(call);")
                fragmentArguments = [returnVariable]
            }
            body.write(lines: checkExceptionLines())
            let liftedValues = try liftingFragment.printCode(fragmentArguments, context)
            assert(liftedValues.count <= 1, "Lifting fragment should produce at most one value")
            return liftedValues.first
        }

        func callConstructor(abiName: String) -> String {
            let call =
                "\(JSGlueVariableScope.reservedInstance).exports.\(abiName)(\(parameterForwardings.joined(separator: ", ")))"
            body.write("const ret = \(call);")
            body.write(lines: checkExceptionLines())
            return "ret"
        }

        private func checkExceptionLines() -> [String] {
            guard effects.isThrows else {
                return []
            }
            let exceptionVariable = JSGlueVariableScope.reservedStorageToReturnException
            return [
                "if (\(exceptionVariable)) {",
                // TODO: Implement "take" operation
                "    const error = \(JSGlueVariableScope.reservedSwift).memory.getObject(\(exceptionVariable));",
                "    \(JSGlueVariableScope.reservedSwift).memory.release(\(exceptionVariable));",
                "    \(exceptionVariable) = undefined;",
                "    throw error;",
                "}",
            ]
        }

        /// Renders the thunk body and optional return; `call`/`callConstructor` put the exception check in `body`.
        func renderFunctionBody(into printer: CodeFragmentPrinter, returnExpr: String?) {
            printer.write(contentsOf: body)
            if let returnExpr = returnExpr {
                printer.write("return \(returnExpr);")
            }
        }

        func renderFunction(
            name: String,
            returnExpr: String?,
            declarationPrefixKeyword: String?
        ) -> [String] {
            let printer = CodeFragmentPrinter()

            printer.write(
                "\(declarationPrefixKeyword.map { "\($0) "} ?? "")\(name)(\(parameterList)) {"
            )
            printer.indent {
                renderFunctionBody(into: printer, returnExpr: returnExpr)
            }
            printer.write("}")

            return printer.lines
        }
    }

    private func inheritedProtocolTSNames(of proto: ExportedProtocol, in skeletons: [ExportedSkeleton]) -> [String]? {
        guard let inherited = proto.inheritedJSProtocols, !inherited.isEmpty else { return nil }
        return inherited.map { baseName in
            for skeleton in skeletons {
                if let base = skeleton.protocols.first(where: { $0.name == baseName }) {
                    return base.resolvedJSName
                }
            }
            return baseName
        }
    }

    /// Resolves public TypeScript names without changing the skeleton's Swift type identities.
    private func resolveTypeScriptType(_ type: BridgeType) -> String {
        return Self.resolveTypeScriptType(type, exportedSkeletons: skeletons.compactMap(\.exported))
    }

    /// Recursively resolves nominal types in signatures shared by the linker and namespace builder.
    fileprivate static func resolveTypeScriptType(_ type: BridgeType, exportedSkeletons: [ExportedSkeleton]) -> String {
        switch type {
        case .caseEnum(let name), .rawValueEnum(let name, _),
            .associatedValueEnum(let name), .namespaceEnum(let name):
            // Look up the enum to get its tsFullPath
            for skeleton in exportedSkeletons {
                for enumDef in skeleton.enums {
                    if enumDef.swiftCallName == name {
                        // Use the stored tsFullPath which has the full namespace
                        switch type {
                        case .namespaceEnum:
                            return enumDef.tsFullPath
                        default:
                            if enumDef.emitStyle == .tsEnum {
                                return enumDef.tsFullPath
                            }
                            return "\(enumDef.tsFullPath)Tag"
                        }
                    }
                }
            }
            return type.tsType
        case .swiftStruct(let name):
            for skeleton in exportedSkeletons {
                for structDef in skeleton.structs {
                    if structDef.swiftCallName == name {
                        return structDef.tsFullPath
                    }
                }
            }
            return type.tsType
        case .swiftHeapObject(let name):
            for skeleton in exportedSkeletons {
                for klass in skeleton.classes {
                    if klass.swiftCallName == name {
                        return klass.resolvedJSName
                    }
                }
            }
            return type.tsType
        case .swiftProtocol(let name):
            for skeleton in exportedSkeletons {
                if let proto = skeleton.protocols.first(where: { $0.name == name }) {
                    return proto.resolvedJSName
                }
            }
            return type.tsType
        case .closure(let signature, _):
            return signature.renderTSFunctionType { resolveTypeScriptType($0, exportedSkeletons: exportedSkeletons) }
        case .alias(_, let underlying):
            return resolveTypeScriptType(underlying, exportedSkeletons: exportedSkeletons)
        case .nullable(let wrapped, let kind):
            let base = resolveTypeScriptType(wrapped, exportedSkeletons: exportedSkeletons)
            return "\(base) | \(kind.absenceLiteral)"
        case .array(let elementType):
            let elementTypeStr = resolveTypeScriptType(elementType, exportedSkeletons: exportedSkeletons)
            // Parenthesize compound types so `[]` binds correctly in TypeScript
            // e.g. `(string | null)[]` not `string | null[]`, `((x: number) => void)[]` not `(x: number) => void[]`
            if elementTypeStr.contains("|") || elementTypeStr.contains("=>") {
                return "(\(elementTypeStr))[]"
            }
            return "\(elementTypeStr)[]"
        case .dictionary(let valueType):
            let valueTypeStr = resolveTypeScriptType(valueType, exportedSkeletons: exportedSkeletons)
            return "Record<string, \(valueTypeStr)>"
        default:
            return type.tsType
        }
    }

    private func renderTSSignature(parameters: [Parameter], returnType: BridgeType, effects: Effects) -> String {
        let returnTypeWithEffect: String
        if effects.isAsync {
            returnTypeWithEffect = "Promise<\(resolveTypeScriptType(returnType))>"
        } else {
            returnTypeWithEffect = resolveTypeScriptType(returnType)
        }
        return "\(renderTSParameterList(parameters)): \(returnTypeWithEffect)"
    }

    private func renderTSParameterList(_ parameters: [Parameter]) -> String {
        let parameterSignatures = zip(parameters, parameters.uniqueJSIdentifiers).map { param, name in
            let optional = param.hasDefault ? "?" : ""
            return "\(name)\(optional): \(resolveTypeScriptType(param.type))"
        }
        return "(\(parameterSignatures.joined(separator: ", ")))"
    }

    private func renderGenericClause(_ genericParameters: [GenericParameter]) -> String {
        guard !genericParameters.isEmpty else { return "" }
        let renderedParameters = genericParameters.map { genericParameter in
            let constraints = genericParameter.constraints.map { resolveTypeScriptType(.swiftProtocol($0)) }
            return constraints.isEmpty
                ? genericParameter.name
                : "\(genericParameter.name) extends \(constraints.joined(separator: " & "))"
        }
        return "<\(renderedParameters.joined(separator: ", "))>"
    }

    private func renderTSPropertyName(_ name: String) -> String {
        // TypeScript allows quoted property names for keys that aren't valid identifiers.
        if name.range(of: #"^[$A-Z_][0-9A-Z_$]*$"#, options: [.regularExpression, .caseInsensitive]) != nil {
            return name
        }
        return "\"\(Self.escapeForJavaScriptStringLiteral(name))\""
    }

    static func escapeForJavaScriptStringLiteral(_ string: String) -> String {
        string
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }

    func renderExportedStructInterface(
        _ structDefinition: ExportedStruct
    ) -> [String] {
        let dtsTypePrinter = CodeFragmentPrinter()
        for line in renderJSDoc(documentation: structDefinition.documentation, parameters: []) {
            dtsTypePrinter.write(line)
        }
        dtsTypePrinter.write("export interface \(structDefinition.resolvedJSName) {")
        dtsTypePrinter.indent {
            for property in structDefinition.properties where !property.isStatic {
                let tsType = resolveTypeScriptType(property.type)
                for line in renderJSDoc(documentation: property.documentation, parameters: []) {
                    dtsTypePrinter.write(line)
                }
                dtsTypePrinter.write("\(property.name): \(tsType);")
            }
            for method in structDefinition.methods where !method.effects.isStatic {
                let jsDocLines = renderJSDoc(
                    documentation: method.documentation,
                    parameters: method.parameters
                )
                dtsTypePrinter.write(lines: jsDocLines)
                let signature = renderTSSignature(
                    parameters: method.parameters,
                    returnType: method.returnType,
                    effects: method.effects
                )
                dtsTypePrinter.write("\(method.resolvedJSName)\(signature);")
            }
        }
        dtsTypePrinter.write("}")
        return dtsTypePrinter.lines
    }

    func renderExportedStructExportEntry(
        _ structDefinition: ExportedStruct
    ) -> [String] {
        let dtsExportEntryPrinter = CodeFragmentPrinter()
        if let constructor = structDefinition.constructor {
            let jsDocLines = renderJSDoc(documentation: constructor.documentation, parameters: constructor.parameters)
            dtsExportEntryPrinter.write(lines: jsDocLines)
            dtsExportEntryPrinter.write(
                "init\(renderTSSignature(parameters: constructor.parameters, returnType: .swiftStruct(structDefinition.swiftCallName), effects: constructor.effects));"
            )
        }
        for property in structDefinition.properties where property.isStatic {
            let readonly = property.isReadonly ? "readonly " : ""
            dtsExportEntryPrinter.write(lines: renderJSDoc(documentation: property.documentation, parameters: []))
            dtsExportEntryPrinter.write(
                "\(readonly)\(property.resolvedJSName): \(resolveTypeScriptType(property.type));"
            )
        }
        for method in structDefinition.methods where method.effects.isStatic {
            let jsDocLines = renderJSDoc(documentation: method.documentation, parameters: method.parameters)
            dtsExportEntryPrinter.write(lines: jsDocLines)
            dtsExportEntryPrinter.write(
                "\(method.resolvedJSName)\(renderTSSignature(parameters: method.parameters, returnType: method.returnType, effects: method.effects));"
            )
        }

        return dtsExportEntryPrinter.lines
    }

    func renderExportedStructJsBody(
        _ structDefinition: ExportedStruct
    ) throws -> [String] {
        let jsPrinter = CodeFragmentPrinter()
        // Constructor as 'init' function
        if let constructor = structDefinition.constructor {
            let thunkBuilder = ExportedThunkBuilder(
                effects: constructor.effects,
                intrinsicRegistry: intrinsicRegistry
            )
            for param in constructor.parameters {
                try thunkBuilder.lowerParameter(param: param)
            }
            let returnExpr = try thunkBuilder.call(
                abiName: constructor.abiName,
                returnType: .swiftStruct(structDefinition.swiftCallName)
            )

            let constructorPrinter = CodeFragmentPrinter()
            constructorPrinter.write("init: function(\(thunkBuilder.parameterList)) {")
            constructorPrinter.indent {
                thunkBuilder.renderFunctionBody(into: constructorPrinter, returnExpr: returnExpr)
            }
            constructorPrinter.write("},")
            jsPrinter.write(lines: constructorPrinter.lines)
        }

        for property in structDefinition.properties where property.isStatic {
            let propertyLines = try renderStaticPropertyForExportObject(
                property: property,
                className: structDefinition.name
            )
            jsPrinter.write(lines: propertyLines)
        }

        for method in structDefinition.methods where method.effects.isStatic {
            let methodLines = try renderStaticMethodForExportObject(method: method)
            jsPrinter.write(lines: methodLines)
        }

        return jsPrinter.lines
    }

    func renderExportedEnum(
        _ enumDefinition: ExportedEnum
    ) throws -> (jsTopLevel: [String], jsExportEntry: [String], dtsType: [String], dtsExportEntry: [String]) {
        var jsTopLevelLines: [String] = []
        var dtsTypeLines: [String] = []
        let scope = JSGlueVariableScope(intrinsicRegistry: intrinsicRegistry)
        let printer = CodeFragmentPrinter()
        let context = IntrinsicJSFragment.PrintCodeContext(
            scope: scope,
            printer: printer
        )
        let enumValuesName = enumDefinition.valuesName

        switch enumDefinition.enumType {
        case .simple:
            let fragment = IntrinsicJSFragment.caseEnumHelper(enumDefinition: enumDefinition)
            _ = try fragment.printCode([enumValuesName], context)
            jsTopLevelLines.append(contentsOf: printer.lines)
        case .rawValue:
            guard enumDefinition.rawType != nil else {
                throw BridgeJSLinkError(message: "Raw value enum \(enumDefinition.name) is missing rawType")
            }

            let fragment = IntrinsicJSFragment.caseEnumHelper(enumDefinition: enumDefinition)
            _ = try fragment.printCode([enumValuesName], context)
            jsTopLevelLines.append(contentsOf: printer.lines)
        case .associatedValue:
            let fragment = IntrinsicJSFragment.associatedValueEnumValues(enumDefinition: enumDefinition)
            _ = try fragment.printCode([enumValuesName], context)
            jsTopLevelLines.append(contentsOf: printer.lines)
        case .namespace:
            break
        }

        if enumDefinition.resolvedJSNamespace == nil {
            dtsTypeLines.append(contentsOf: generateDeclarations(enumDefinition: enumDefinition))
        }

        var jsExportEntryLines: [String] = []
        var dtsExportEntryLines: [String] = []

        if enumDefinition.enumType != .namespace
            && enumDefinition.emitStyle != .tsEnum
            && enumDefinition.resolvedJSNamespace == nil
        {
            var enumMethodLines: [String] = []
            for function in enumDefinition.staticMethods {
                let methodLines = try renderStaticMethodForExportObject(method: function)
                enumMethodLines.append(contentsOf: methodLines)
            }

            var enumPropertyLines: [String] = []
            for property in enumDefinition.staticProperties {
                let propertyLines = try renderStaticPropertyForExportObject(
                    property: property,
                    className: nil
                )
                enumPropertyLines.append(contentsOf: propertyLines)
            }

            let exportsPrinter = CodeFragmentPrinter()

            if !enumMethodLines.isEmpty || !enumPropertyLines.isEmpty {
                exportsPrinter.write("\(enumDefinition.resolvedJSName): {")
                exportsPrinter.indent {
                    exportsPrinter.write("...\(enumValuesName),")
                    var allLines = enumMethodLines + enumPropertyLines
                    if let lastLineIndex = allLines.indices.last, allLines[lastLineIndex].hasSuffix(",") {
                        allLines[lastLineIndex] = String(allLines[lastLineIndex].dropLast())
                    }
                    exportsPrinter.write(lines: allLines)
                }
                exportsPrinter.write("},")
            } else {
                exportsPrinter.write("\(enumDefinition.resolvedJSName): \(enumValuesName),")
            }

            jsExportEntryLines = exportsPrinter.lines
            dtsExportEntryLines = ["\(enumDefinition.resolvedJSName): \(enumDefinition.objectTypeName)"]
        }

        return (jsTopLevelLines, jsExportEntryLines, dtsTypeLines, dtsExportEntryLines)
    }

    private func generateDeclarations(enumDefinition: ExportedEnum) -> [String] {
        let printer = CodeFragmentPrinter()
        let enumValuesName = enumDefinition.valuesName

        for line in renderJSDoc(documentation: enumDefinition.documentation, parameters: []) {
            printer.write(line)
        }

        switch enumDefinition.emitStyle {
        case .tsEnum:
            switch enumDefinition.enumType {
            case .simple, .rawValue:
                printer.write("export enum \(enumDefinition.resolvedJSName) {")
                printer.indent {
                    for (index, enumCase) in enumDefinition.cases.enumerated() {
                        let caseName = enumCase.name.capitalizedFirstLetter
                        let value = enumCase.jsValue(
                            rawType: enumDefinition.rawType,
                            index: index
                        )
                        printer.write("\(caseName) = \(value),")
                    }
                }
                printer.write("}")
                printer.nextLine()
            case .associatedValue, .namespace:
                break
            }

        case .const:
            printer.write("export const \(enumValuesName): {")
            switch enumDefinition.enumType {
            case .simple, .rawValue:
                printer.indent {
                    for (index, enumCase) in enumDefinition.cases.enumerated() {
                        let caseName = enumCase.name.capitalizedFirstLetter
                        let value = enumCase.jsValue(
                            rawType: enumDefinition.rawType,
                            index: index
                        )
                        printer.write("readonly \(caseName): \(value);")
                    }

                }
                printer.write("};")
                printer.write(
                    "export type \(enumDefinition.resolvedJSName)Tag = typeof \(enumValuesName)[keyof typeof \(enumValuesName)];"
                )
                printer.nextLine()
            case .associatedValue:
                printer.indent {
                    printer.write("readonly Tag: {")
                    printer.indent {
                        for (index, enumCase) in enumDefinition.cases.enumerated() {
                            let caseName = enumCase.name.capitalizedFirstLetter
                            printer.write("readonly \(caseName): \(index);")
                        }
                    }
                    printer.write("};")

                }
                printer.write("};")
                printer.nextLine()

                var unionParts: [String] = []
                for enumCase in enumDefinition.cases {
                    if enumCase.associatedValues.isEmpty {
                        unionParts.append(
                            "{ tag: typeof \(enumValuesName).Tag.\(enumCase.name.capitalizedFirstLetter) }"
                        )
                    } else {
                        var fields: [String] = [
                            "tag: typeof \(enumValuesName).Tag.\(enumCase.name.capitalizedFirstLetter)"
                        ]
                        for (associatedValueIndex, associatedValue) in enumCase.associatedValues.enumerated() {
                            let prop = associatedValue.label ?? "param\(associatedValueIndex)"
                            fields.append("\(prop): \(resolveTypeScriptType(associatedValue.type))")
                        }
                        unionParts.append("{ \(fields.joined(separator: "; ")) }")
                    }
                }

                let unionTypeName =
                    enumDefinition.emitStyle == .tsEnum
                    ? enumDefinition.resolvedJSName : "\(enumDefinition.resolvedJSName)Tag"
                printer.write("export type \(unionTypeName) =")
                printer.write("  " + unionParts.joined(separator: " | "))
                printer.nextLine()
            case .namespace:
                break
            }
        }
        return printer.lines
    }

}

extension BridgeJSLink {

    func renderExportedFunction(
        function: ExportedFunction
    ) throws -> (js: [String], dts: [String]) {
        if function.effects.isStatic, let staticContext = function.staticContext {
            return try renderStaticFunction(function: function, staticContext: staticContext)
        }

        let thunkBuilder = ExportedThunkBuilder(
            effects: function.effects,
            intrinsicRegistry: intrinsicRegistry
        )
        for param in function.parameters {
            try thunkBuilder.lowerParameter(param: param)
        }
        let returnExpr = try thunkBuilder.call(abiName: function.abiName, returnType: function.returnType)
        let funcLines = thunkBuilder.renderFunction(
            name: function.abiName,
            returnExpr: returnExpr,
            declarationPrefixKeyword: "function"
        )
        var dtsLines: [String] = []

        dtsLines.append(contentsOf: renderJSDoc(documentation: function.documentation, parameters: function.parameters))

        dtsLines.append(
            "\(function.resolvedJSName)\(renderTSSignature(parameters: function.parameters, returnType: function.returnType, effects: function.effects));"
        )

        return (funcLines, dtsLines)
    }

    private func renderStaticFunction(
        function: ExportedFunction,
        staticContext: StaticContext
    ) throws -> (js: [String], dts: [String]) {
        switch staticContext {
        case .className(let name), .structName(let name):
            return try renderStaticFunction(function: function, className: name)
        case .enumName(let enumName):
            return try renderEnumStaticFunction(function: function, enumName: enumName)
        case .namespaceEnum:
            if let namespace = function.namespace, !namespace.isEmpty {
                return try renderNamespaceFunction(
                    function: function,
                    namespace: namespace.joined(separator: ".")
                )
            } else {
                return try renderExportedFunction(function: function)
            }
        }
    }

    private func renderStaticFunction(
        function: ExportedFunction,
        className: String
    ) throws -> (js: [String], dts: [String]) {
        let thunkBuilder = ExportedThunkBuilder(
            effects: function.effects,
            intrinsicRegistry: intrinsicRegistry
        )
        for param in function.parameters {
            try thunkBuilder.lowerParameter(param: param)
        }
        let returnExpr = try thunkBuilder.call(abiName: function.abiName, returnType: function.returnType)

        let funcLines = thunkBuilder.renderFunction(
            name: function.resolvedJSName,
            returnExpr: returnExpr,
            declarationPrefixKeyword: "static"
        )

        var dtsLines: [String] = []

        dtsLines.append(contentsOf: renderJSDoc(documentation: function.documentation, parameters: function.parameters))

        dtsLines.append(
            "static \(function.resolvedJSName)\(renderTSSignature(parameters: function.parameters, returnType: function.returnType, effects: function.effects));"
        )

        return (funcLines, dtsLines)
    }

    private func renderEnumStaticFunction(
        function: ExportedFunction,
        enumName: String
    ) throws -> (js: [String], dts: [String]) {
        let thunkBuilder = ExportedThunkBuilder(
            effects: function.effects,
            intrinsicRegistry: intrinsicRegistry
        )
        for param in function.parameters {
            try thunkBuilder.lowerParameter(param: param)
        }
        let returnExpr = try thunkBuilder.call(abiName: function.abiName, returnType: function.returnType)

        let printer = CodeFragmentPrinter()
        printer.write("\(function.resolvedJSName)(\(thunkBuilder.parameterList)) {")
        printer.indent {
            thunkBuilder.renderFunctionBody(into: printer, returnExpr: returnExpr)
        }
        printer.write("},")

        var dtsLines: [String] = []

        dtsLines.append(contentsOf: renderJSDoc(documentation: function.documentation, parameters: function.parameters))

        dtsLines.append(
            "\(function.resolvedJSName)\(renderTSSignature(parameters: function.parameters, returnType: function.returnType, effects: function.effects));"
        )

        return (printer.lines, dtsLines)
    }

    private func renderNamespaceFunction(
        function: ExportedFunction,
        namespace: String
    ) throws -> (js: [String], dts: [String]) {
        let thunkBuilder = ExportedThunkBuilder(
            effects: function.effects,
            intrinsicRegistry: intrinsicRegistry
        )
        for param in function.parameters {
            try thunkBuilder.lowerParameter(param: param)
        }
        let returnExpr = try thunkBuilder.call(abiName: function.abiName, returnType: function.returnType)

        let funcLines = thunkBuilder.renderFunction(
            name: function.abiName,
            returnExpr: returnExpr,
            declarationPrefixKeyword: "function"
        )

        let dtsLines: [String] = []

        return (funcLines, dtsLines)
    }

    /// Renders a static method for use in an export object
    private func renderStaticMethodForExportObject(
        method: ExportedFunction
    ) throws -> [String] {
        let thunkBuilder = ExportedThunkBuilder(
            effects: method.effects,
            intrinsicRegistry: intrinsicRegistry
        )
        for param in method.parameters {
            try thunkBuilder.lowerParameter(param: param)
        }
        let returnExpr = try thunkBuilder.call(abiName: method.abiName, returnType: method.returnType)

        let methodPrinter = CodeFragmentPrinter()
        methodPrinter.write(
            "\(method.resolvedJSName): function(\(thunkBuilder.parameterList)) {"
        )
        methodPrinter.indent {
            thunkBuilder.renderFunctionBody(into: methodPrinter, returnExpr: returnExpr)
        }
        methodPrinter.write("},")
        return methodPrinter.lines
    }

    /// Renders a static property getter/setter for use in an export object
    private func renderStaticPropertyForExportObject(
        property: ExportedProperty,
        className: String?
    ) throws -> [String] {
        let propertyPrinter = CodeFragmentPrinter()

        // Generate getter
        let getterThunkBuilder = ExportedThunkBuilder(
            effects: Effects(isAsync: false, isThrows: false),
            intrinsicRegistry: intrinsicRegistry
        )
        let getterReturnExpr = try getterThunkBuilder.call(
            abiName: className != nil
                ? property.getterAbiName(className: className!)
                : property.getterAbiName(),
            returnType: property.type
        )

        propertyPrinter.write("get \(property.resolvedJSName)() {")
        propertyPrinter.indent {
            getterThunkBuilder.renderFunctionBody(into: propertyPrinter, returnExpr: getterReturnExpr)
        }
        propertyPrinter.write("},")

        // Generate setter if not readonly
        if !property.isReadonly {
            let setterThunkBuilder = ExportedThunkBuilder(
                effects: Effects(isAsync: false, isThrows: false),
                intrinsicRegistry: intrinsicRegistry
            )
            try setterThunkBuilder.lowerParameter(
                param: Parameter(label: "value", name: "value", type: property.type)
            )
            _ = try setterThunkBuilder.call(
                abiName: className != nil
                    ? property.setterAbiName(className: className!)
                    : property.setterAbiName(),
                returnType: .void
            )

            propertyPrinter.write("set \(property.resolvedJSName)(\(setterThunkBuilder.parameterList)) {")
            propertyPrinter.indent {
                setterThunkBuilder.renderFunctionBody(into: propertyPrinter, returnExpr: nil)
            }
            propertyPrinter.write("},")
        }

        return propertyPrinter.lines
    }

    func renderExportedClass(
        _ klass: ExportedClass
    ) throws -> (js: [String], dtsType: [String]) {
        let jsPrinter = CodeFragmentPrinter()
        let dtsTypePrinter = CodeFragmentPrinter()

        for line in renderJSDoc(documentation: klass.documentation, parameters: []) {
            dtsTypePrinter.write(line)
        }
        dtsTypePrinter.write("export interface \(klass.resolvedJSName) extends SwiftHeapObject {")
        jsPrinter.write("class \(klass.resolvedJSName) extends SwiftHeapObject {")

        // Per-class identity mode: determine at codegen time whether this class uses identity caching
        let useIdentity = shouldUseIdentityCache(for: klass)
        jsPrinter.indent {
            if useIdentity {
                jsPrinter.write("static __identityCache = new Map();")
                jsPrinter.nextLine()
            }
            jsPrinter.write("static __construct(ptr) {")
            jsPrinter.indent {
                if useIdentity {
                    jsPrinter.write(
                        "return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_\(klass.abiName)_deinit, \(klass.resolvedJSName).prototype, \(klass.resolvedJSName).__identityCache);"
                    )
                } else {
                    jsPrinter.write(
                        "return SwiftHeapObject.__wrap(ptr, instance.exports.bjs_\(klass.abiName)_deinit, \(klass.resolvedJSName).prototype, null);"
                    )
                }
            }
            jsPrinter.write("}")
            jsPrinter.nextLine()
        }

        if let constructor: ExportedConstructor = klass.constructor {
            let thunkBuilder = ExportedThunkBuilder(
                effects: constructor.effects,
                intrinsicRegistry: intrinsicRegistry
            )
            for param in constructor.parameters {
                try thunkBuilder.lowerParameter(param: param)
            }

            jsPrinter.indent {
                jsPrinter.write("constructor(\(thunkBuilder.parameterList)) {")
                let returnExpr = thunkBuilder.callConstructor(abiName: constructor.abiName)
                let constructCall = "\(klass.resolvedJSName).__construct(\(returnExpr))"
                jsPrinter.indent {
                    thunkBuilder.renderFunctionBody(
                        into: jsPrinter,
                        returnExpr: constructCall
                    )
                }
                jsPrinter.write("}")
            }
        }

        for method in klass.methods {
            if method.effects.isStatic {
                let thunkBuilder = ExportedThunkBuilder(
                    effects: method.effects,
                    intrinsicRegistry: intrinsicRegistry
                )
                for param in method.parameters {
                    try thunkBuilder.lowerParameter(param: param)
                }
                let returnExpr = try thunkBuilder.call(abiName: method.abiName, returnType: method.returnType)

                jsPrinter.indent {
                    jsPrinter.write(
                        lines: thunkBuilder.renderFunction(
                            name: method.resolvedJSName,
                            returnExpr: returnExpr,
                            declarationPrefixKeyword: "static"
                        )
                    )
                }
            } else {
                let thunkBuilder = ExportedThunkBuilder(
                    effects: method.effects,
                    intrinsicRegistry: intrinsicRegistry
                )
                thunkBuilder.lowerSelf()
                for param in method.parameters {
                    try thunkBuilder.lowerParameter(param: param)
                }
                let returnExpr = try thunkBuilder.call(abiName: method.abiName, returnType: method.returnType)

                jsPrinter.indent {
                    jsPrinter.write(
                        lines: thunkBuilder.renderFunction(
                            name: method.resolvedJSName,
                            returnExpr: returnExpr,
                            declarationPrefixKeyword: nil
                        )
                    )
                }

                dtsTypePrinter.indent {
                    for line in renderJSDoc(
                        documentation: method.documentation,
                        parameters: method.parameters
                    ) {
                        dtsTypePrinter.write(line)
                    }
                    dtsTypePrinter.write(
                        "\(method.resolvedJSName)\(renderTSSignature(parameters: method.parameters, returnType: method.returnType, effects: method.effects));"
                    )
                }
            }
        }

        // Generate property getters and setters
        for property in klass.properties {
            try renderClassProperty(
                property: property,
                className: klass.abiName,
                isStatic: property.isStatic,
                jsPrinter: jsPrinter,
                dtsPrinter: dtsTypePrinter
            )
        }

        jsPrinter.write("}")
        dtsTypePrinter.write("}")

        return (jsPrinter.lines, dtsTypePrinter.lines)
    }

    func renderExportedClassExportEntryBody(
        _ klass: ExportedClass
    ) -> [String] {
        let printer = CodeFragmentPrinter()
        if let constructor = klass.constructor {
            printer.write(
                lines: renderJSDoc(documentation: constructor.documentation, parameters: constructor.parameters)
            )
            printer.write(
                "new\(renderTSSignature(parameters: constructor.parameters, returnType: .swiftHeapObject(klass.swiftCallName), effects: constructor.effects));"
            )
        }
        for method in klass.methods where method.effects.isStatic {
            printer.write(lines: renderJSDoc(documentation: method.documentation, parameters: method.parameters))
            printer.write(
                "\(method.resolvedJSName)\(renderTSSignature(parameters: method.parameters, returnType: method.returnType, effects: method.effects));"
            )
        }
        for property in klass.properties where property.isStatic {
            let readonly = property.isReadonly ? "readonly " : ""
            printer.write(lines: renderJSDoc(documentation: property.documentation, parameters: []))
            printer.write("\(readonly)\(property.resolvedJSName): \(resolveTypeScriptType(property.type));")
        }
        return printer.lines
    }

    func renderExportedClassDeclaration(
        _ klass: ExportedClass
    ) -> [String] {
        let printer = CodeFragmentPrinter()
        printer.write(lines: renderJSDoc(documentation: klass.documentation, parameters: []))
        printer.write("class \(klass.resolvedJSName) {")
        printer.indent {
            if let constructor = klass.constructor {
                printer.write(
                    lines: renderJSDoc(documentation: constructor.documentation, parameters: constructor.parameters)
                )
                printer.write("constructor\(renderTSParameterList(constructor.parameters));")
            }
            for method in klass.methods.sorted(by: { $0.resolvedJSName < $1.resolvedJSName }) {
                let staticKeyword = method.effects.isStatic ? "static " : ""
                printer.write(lines: renderJSDoc(documentation: method.documentation, parameters: method.parameters))
                printer.write(
                    "\(staticKeyword)\(method.resolvedJSName)\(renderTSSignature(parameters: method.parameters, returnType: method.returnType, effects: method.effects));"
                )
            }
            for property in klass.properties.sorted(by: { $0.resolvedJSName < $1.resolvedJSName }) {
                let staticKeyword = property.isStatic ? "static " : ""
                let readonly = property.isReadonly ? "readonly " : ""
                printer.write(lines: renderJSDoc(documentation: property.documentation, parameters: []))
                printer.write(
                    "\(staticKeyword)\(readonly)\(property.resolvedJSName): \(resolveTypeScriptType(property.type));"
                )
            }
            printer.write("release(): void;")
        }
        printer.write("}")
        return printer.lines
    }

    private func renderClassProperty(
        property: ExportedProperty,
        className: String,
        isStatic: Bool,
        jsPrinter: CodeFragmentPrinter,
        dtsPrinter: CodeFragmentPrinter
    ) throws {
        let getterThunkBuilder = ExportedThunkBuilder(
            effects: Effects(isAsync: false, isThrows: false),
            intrinsicRegistry: intrinsicRegistry
        )
        if !isStatic {
            getterThunkBuilder.lowerSelf()
        }

        let getterAbiName = isStatic ? property.getterAbiName() : property.getterAbiName(className: className)
        let getterReturnExpr = try getterThunkBuilder.call(abiName: getterAbiName, returnType: property.type)

        let getterKeyword = isStatic ? "static get" : "get"
        jsPrinter.indent {
            jsPrinter.write(
                lines: getterThunkBuilder.renderFunction(
                    name: property.resolvedJSName,
                    returnExpr: getterReturnExpr,
                    declarationPrefixKeyword: getterKeyword
                )
            )
        }

        // Generate setter if not readonly
        if !property.isReadonly {
            let setterThunkBuilder = ExportedThunkBuilder(
                effects: Effects(isAsync: false, isThrows: false),
                intrinsicRegistry: intrinsicRegistry
            )
            if !isStatic {
                setterThunkBuilder.lowerSelf()
            }
            try setterThunkBuilder.lowerParameter(
                param: Parameter(label: "value", name: "value", type: property.type)
            )

            let setterAbiName = isStatic ? property.setterAbiName() : property.setterAbiName(className: className)
            _ = try setterThunkBuilder.call(abiName: setterAbiName, returnType: .void)

            let setterKeyword = isStatic ? "static set" : "set"
            jsPrinter.indent {
                jsPrinter.write(
                    lines: setterThunkBuilder.renderFunction(
                        name: property.resolvedJSName,
                        returnExpr: nil,
                        declarationPrefixKeyword: setterKeyword
                    )
                )
            }
        }

        // Add instance property to TypeScript interface definition
        if !isStatic {
            let readonly = property.isReadonly ? "readonly " : ""
            dtsPrinter.indent {
                for line in renderJSDoc(documentation: property.documentation, parameters: []) {
                    dtsPrinter.write(line)
                }
                dtsPrinter.write("\(readonly)\(property.resolvedJSName): \(resolveTypeScriptType(property.type));")
            }
        }
    }

    class ImportedThunkBuilder {
        let body: CodeFragmentPrinter
        let scope: JSGlueVariableScope
        let effects: Effects
        let returnType: BridgeType
        let context: BridgeContext
        var parameterNames: [String] = []
        var parameterForwardings: [String] = []
        var returnExpr: String?
        var genericCodecVariables: [String: String] = [:]
        var genericTypeIdParameters: [String: String] = [:]
        let printContext: IntrinsicJSFragment.PrintCodeContext

        init(
            effects: Effects,
            returnType: BridgeType,
            context: BridgeContext = .importTS,
            intrinsicRegistry: JSIntrinsicRegistry
        ) {
            self.body = CodeFragmentPrinter()
            self.scope = JSGlueVariableScope(intrinsicRegistry: intrinsicRegistry)
            self.context = context
            self.effects = effects
            self.returnType = returnType
            self.printContext = IntrinsicJSFragment.PrintCodeContext(
                scope: scope,
                printer: body,
                hasDirectAccessToSwiftClass: false,
            )
        }

        func liftSelf() {
            parameterNames.append("self")
        }

        func declareGenericCodecs(genericParameters: [String]) throws {
            if !genericParameters.isEmpty {
                // The combinators build on the primitive codecs (e.g. dictionary keys use the string codec)
                ContainerCodecJS.registerCombinators(scope: scope)
                try ContainerCodecJS.registerPrimitiveCodecs(context: printContext)
            }
            for genericParam in genericParameters {
                let typeIdParam = scope.variable("\(genericParam.lowercased())TypeId")
                let codecVar = scope.variable("codec\(genericParam)")
                body.write("const \(codecVar) = __bjs_codecForTypeId(\(typeIdParam));")
                genericCodecVariables[genericParam] = codecVar
                genericTypeIdParameters[genericParam] = typeIdParam
            }
        }

        func liftParameter(param: Parameter) throws {
            if let name = param.type.referencedGenericName {
                guard let codecVar = genericCodecVariables[name] else {
                    throw BridgeJSLinkError(
                        message: "Generic codec for '\(name)' was not declared before lifting parameter '\(param.name)'"
                    )
                }
                let valueVar = scope.variable(param.escapedJSIdentifier)
                let liftExpr =
                    GenericJSCodegen.genericCodecLiftExpression(type: param.type, codec: codecVar)
                    ?? "\(codecVar).lift()"
                body.write("const \(valueVar) = \(liftExpr);")
                parameterForwardings.append(valueVar)
                return
            }
            let liftingFragment = try IntrinsicJSFragment.liftParameter(type: param.type, context: context)
            let valuesToLift: [String]
            if liftingFragment.parameters.count == 0 {
                valuesToLift = []
            } else if liftingFragment.parameters.count == 1 {
                let name = scope.variable(param.escapedJSIdentifier)
                parameterNames.append(name)
                valuesToLift = [name]
            } else {
                valuesToLift = liftingFragment.parameters.map { scope.variable(param.name + $0.capitalizedFirstLetter) }
                parameterNames.append(contentsOf: valuesToLift)
            }
            let liftedValues = try liftingFragment.printCode(valuesToLift, printContext)
            assert(liftedValues.count == 1, "Lifting fragment should produce exactly one value")
            parameterForwardings.append(contentsOf: liftedValues)
        }

        func liftParametersAndGenericTypeIds(_ parameters: [Parameter], genericParameters: [String]) throws {
            try declareGenericCodecs(genericParameters: genericParameters)
            for param in parameters {
                try liftParameter(param: param)
            }
            for genericParam in genericParameters {
                parameterNames.append(genericTypeIdParameters[genericParam] ?? genericParam)
            }
        }

        func renderFunction(name: String?) -> [String] {
            if effects.isAsync {
                return renderAsyncFunction(name: name)
            } else {
                return renderSyncFunction(name: name, returnExpr: returnExpr, returnType: returnType)
            }
        }

        private func renderSyncFunction(
            name: String?,
            returnExpr: String?,
            returnType: BridgeType
        ) -> [String] {
            let printer = CodeFragmentPrinter()

            printer.write("function\(name.map { " \($0)" } ?? "")(\(parameterNames.joined(separator: ", "))) {")
            printer.indent {
                printer.write("try {")
                printer.indent {
                    printer.write(contentsOf: body)
                    if let returnExpr = returnExpr {
                        printer.write("return \(returnExpr);")
                    }
                }
                printer.write("} catch (error) {")
                printer.indent {
                    printer.write("setException(error);")
                    if let abiReturnType = returnType.abiReturnType {
                        printer.write("return \(abiReturnType.placeholderValue)")
                    }
                }
                printer.write("}")
            }
            printer.write("}")

            return printer.lines
        }

        /// Renders an async import function with resolve/reject closure refs.
        ///
        /// The generated function takes `resolveRef` and `rejectRef` as the first parameters
        /// and settles them with the result of the import call.
        private func renderAsyncFunction(name: String?) -> [String] {
            let printer = CodeFragmentPrinter()
            let allParams = ["resolveRef", "rejectRef"] + parameterNames
            printer.write("function\(name.map { " \($0)" } ?? "")(\(allParams.joined(separator: ", "))) {")
            printer.indent {
                let s = JSGlueVariableScope.reservedSwift
                printer.write("const resolve = \(s).memory.getObject(resolveRef);")
                printer.write("const reject = \(s).memory.getObject(rejectRef);")
                printer.write("try {")
                printer.indent {
                    printer.write(contentsOf: body)
                }
                printer.write("} catch (error) {")
                printer.indent {
                    printer.write("reject(error);")
                }
                printer.write("}")
            }
            printer.write("}")
            return printer.lines
        }

        func call(name: String, fromObjectExpr: String) throws {
            let calleeExpr = Self.propertyAccessExpr(objectExpr: fromObjectExpr, propertyName: name)
            return try self.call(calleeExpr: calleeExpr)
        }

        func call(name: String) throws {
            return try call(name: name, fromObjectExpr: "imports")
        }

        func call(calleeExpr: String) throws {
            let callExpr = "\(calleeExpr)(\(parameterForwardings.joined(separator: ", ")))"
            try self.call(callExpr: callExpr)
        }

        private func call(callExpr: String) throws {
            if effects.isAsync {
                body.write("Promise.resolve(\(callExpr)).then(resolve).catch(reject);")
                return
            }
            if let name = returnType.referencedGenericName {
                guard let codecVar = genericCodecVariables[name] else {
                    throw BridgeJSLinkError(
                        message: "Generic codec for return type '\(name)' was not declared before the call"
                    )
                }
                let resultVariable = scope.variable("ret")
                body.write("let \(resultVariable) = \(callExpr);")
                let lowerStmt =
                    GenericJSCodegen.genericCodecLowerStatement(
                        type: returnType,
                        codec: codecVar,
                        value: resultVariable
                    )
                    ?? "\(codecVar).lower(\(resultVariable));"
                body.write(lowerStmt)
                self.returnExpr = nil
                return
            }
            let loweringFragment = try IntrinsicJSFragment.lowerReturn(type: returnType, context: context)
            let returnExpr: String?
            if loweringFragment.parameters.count == 0 {
                body.write("\(callExpr);")
                returnExpr = nil
            } else {
                let resultVariable = scope.variable("ret")
                body.write("let \(resultVariable) = \(callExpr);")
                returnExpr = resultVariable
            }
            self.returnExpr = try lowerReturnValue(
                returnType: returnType,
                returnExpr: returnExpr,
                loweringFragment: loweringFragment
            )
        }

        func callConstructor(jsName: String, swiftTypeName: String, fromObjectExpr: String) throws {
            try callConstructor(
                ctorExpr: Self.propertyAccessExpr(objectExpr: fromObjectExpr, propertyName: jsName),
                swiftTypeName: swiftTypeName
            )
        }

        func callConstructor(ctorExpr: String, swiftTypeName: String) throws {
            let call = "new \(ctorExpr)(\(parameterForwardings.joined(separator: ", ")))"
            let type: BridgeType = .jsObject(swiftTypeName)
            let loweringFragment = try IntrinsicJSFragment.lowerReturn(type: type, context: context)
            self.returnExpr = try lowerReturnValue(
                returnType: type,
                returnExpr: call,
                loweringFragment: loweringFragment
            )
        }

        func callConstructor(jsName: String, swiftTypeName: String) throws {
            return try callConstructor(jsName: jsName, swiftTypeName: swiftTypeName, fromObjectExpr: "imports")
        }

        func callMethod(name: String) throws {
            let objectExpr = "\(JSGlueVariableScope.reservedSwift).memory.getObject(self)"
            let calleeExpr = Self.propertyAccessExpr(objectExpr: objectExpr, propertyName: name)
            return try call(calleeExpr: calleeExpr)
        }

        func callStaticMethod(on objectExpr: String, name: String) throws {
            let calleeExpr = Self.propertyAccessExpr(objectExpr: objectExpr, propertyName: name)
            return try call(calleeExpr: calleeExpr)
        }

        func callPropertyGetter(name: String) throws {
            let objectExpr = "\(JSGlueVariableScope.reservedSwift).memory.getObject(self)"
            let accessExpr = Self.propertyAccessExpr(objectExpr: objectExpr, propertyName: name)
            if context == .exportSwift, returnType.usesSideChannelForOptionalReturn() {
                guard case .nullable(let wrappedType, _) = returnType else {
                    fatalError("usesSideChannelForOptionalReturn returned true for non-optional type")
                }

                let resultVar = scope.variable("ret")
                body.write(
                    "let \(resultVar) = \(accessExpr);"
                )

                let fragment = try IntrinsicJSFragment.protocolPropertyOptionalToSideChannel(wrappedType: wrappedType)
                _ = try fragment.printCode([resultVar], printContext)
                // Side-channel types return nil (no direct return value)
                self.returnExpr = nil
                return
            }

            return try call(callExpr: accessExpr)
        }

        func callPropertySetter(name: String) {
            let objectExpr = "\(JSGlueVariableScope.reservedSwift).memory.getObject(self)"
            let accessExpr = Self.propertyAccessExpr(objectExpr: objectExpr, propertyName: name)
            let call = "\(accessExpr) = \(parameterForwardings.joined(separator: ", "))"
            body.write("\(call);")
        }

        func getImportProperty(name: String, fromObjectExpr: String, returnType: BridgeType) throws {
            try getImportProperty(
                accessExpr: Self.propertyAccessExpr(objectExpr: fromObjectExpr, propertyName: name),
                returnType: returnType
            )
        }

        func getImportProperty(accessExpr expr: String, returnType: BridgeType) throws {
            if returnType == .void {
                throw BridgeJSLinkError(message: "Void is not supported for imported JS properties")
            }

            let loweringFragment = try IntrinsicJSFragment.lowerReturn(type: returnType, context: context)

            let returnExpr: String?
            if loweringFragment.parameters.count == 0 {
                body.write("\(expr);")
                returnExpr = nil
            } else {
                let resultVariable = scope.variable("ret")
                body.write("let \(resultVariable) = \(expr);")
                returnExpr = resultVariable
            }

            self.returnExpr = try lowerReturnValue(
                returnType: returnType,
                returnExpr: returnExpr,
                loweringFragment: loweringFragment
            )
        }

        func getImportProperty(name: String, returnType: BridgeType) throws {
            return try getImportProperty(name: name, fromObjectExpr: "imports", returnType: returnType)
        }

        private func lowerReturnValue(
            returnType: BridgeType,
            returnExpr: String?,
            loweringFragment: IntrinsicJSFragment
        ) throws -> String? {
            assert(loweringFragment.parameters.count <= 1, "Lowering fragment should have at most one parameter")
            let loweredValues = try loweringFragment.printCode(
                returnExpr.map { [$0] } ?? [],
                printContext
            )
            assert(loweredValues.count <= 1, "Lowering fragment should produce at most one value")
            return loweredValues.first
        }

        static func propertyAccessExpr(objectExpr: String, propertyName: String) -> String {
            if ImportedJSModuleRegistry.isValidJSIdentifier(propertyName) {
                return "\(objectExpr).\(propertyName)"
            }
            let escapedName = BridgeJSLink.escapeForJavaScriptStringLiteral(propertyName)
            return "\(objectExpr)[\"\(escapedName)\"]"
        }
    }

    class ImportObjectBuilder {
        var moduleName: String
        private let importedPrinter: CodeFragmentPrinter = CodeFragmentPrinter()
        private let dtsImportPrinter: CodeFragmentPrinter = CodeFragmentPrinter()
        var importedLines: [String] {
            importedPrinter.lines
        }

        var dtsImportLines: [String] {
            dtsImportPrinter.lines
        }

        init(moduleName: String) {
            self.moduleName = moduleName
            importedPrinter.write(
                "const \(moduleName) = importObject[\"\(moduleName)\"] = importObject[\"\(moduleName)\"] || {};"
            )
        }

        func assignToImportObject(name: String, function: [String]) {
            var js = function
            js[0] = "\(moduleName)[\"\(name)\"] = " + js[0]
            importedPrinter.write(lines: js)
        }

        func appendDts(_ lines: [String]) {
            dtsImportPrinter.write(lines: lines)
        }
    }

    struct NamespaceBuilder {
        func collectAllNamespacePaths(exportedSkeletons: [ExportedSkeleton]) -> Set<[String]> {
            return Set(
                exportedSkeletons.flatMap { skeleton in
                    let itemNamespaces =
                        (skeleton.functions.compactMap(\.namespace) + skeleton.classes.compactMap(\.resolvedJSNamespace)
                            + skeleton.enums.filter { $0.resolvedJSNamespace != nil && $0.enumType != .namespace }
                            .compactMap(\.resolvedJSNamespace))

                    let namespaceEnumPaths = skeleton.enums
                        .filter { $0.enumType == .namespace }
                        .filter { !$0.staticProperties.isEmpty || !$0.staticMethods.isEmpty }
                        .map(\.tsPathComponents)

                    return itemNamespaces + namespaceEnumPaths
                }
            )
        }

        func buildNamespaceInitialization(exportedSkeletons: [ExportedSkeleton]) -> [String] {
            let globalSkeletons = exportedSkeletons.filter { $0.exposeToGlobal }
            guard !globalSkeletons.isEmpty else { return [] }
            let allNamespacePaths = collectAllNamespacePaths(exportedSkeletons: globalSkeletons)
            return generateNamespaceInitializationCode(namespacePaths: allNamespacePaths)
        }

        func buildTopLevelNamespaceInitialization(
            exportedSkeletons: [ExportedSkeleton]
        ) -> [String] {
            let globalSkeletons = exportedSkeletons.filter { $0.exposeToGlobal }
            guard !globalSkeletons.isEmpty else { return [] }

            var namespacedEnumPaths: Set<[String]> = []
            for skeleton in globalSkeletons {
                for enumDef in skeleton.enums where enumDef.resolvedJSNamespace != nil && enumDef.enumType != .namespace
                {
                    namespacedEnumPaths.insert(enumDef.resolvedJSNamespace!)
                }
            }

            let initCode = generateNamespaceInitializationCode(namespacePaths: namespacedEnumPaths)

            let printer = CodeFragmentPrinter()
            printer.write(lines: initCode)

            for skeleton in globalSkeletons {
                for enumDef in skeleton.enums where enumDef.resolvedJSNamespace != nil && enumDef.enumType != .namespace
                {
                    let namespacePath = enumDef.resolvedJSNamespace!.joined(separator: ".")
                    printer.write("globalThis.\(namespacePath).\(enumDef.valuesName) = \(enumDef.valuesName);")
                }
            }

            return printer.lines
        }

        func buildGlobalThisAssignments(exportedSkeletons: [ExportedSkeleton]) -> [String] {
            let printer = CodeFragmentPrinter()

            for skeleton in exportedSkeletons where skeleton.exposeToGlobal {
                for klass in skeleton.classes where klass.resolvedJSNamespace != nil {
                    let namespacePath = klass.resolvedJSNamespace!.joined(separator: ".")
                    printer.write(
                        "globalThis.\(namespacePath).\(klass.resolvedJSName) = exports.\(namespacePath).\(klass.resolvedJSName);"
                    )
                }
                for function in skeleton.functions where function.namespace != nil {
                    let namespacePath = function.namespace!.joined(separator: ".")
                    printer.write(
                        "globalThis.\(namespacePath).\(function.resolvedJSName) = exports.\(namespacePath).\(function.resolvedJSName);"
                    )
                }
                for enumDef in skeleton.enums where enumDef.enumType == .namespace {
                    for function in enumDef.staticMethods {
                        let namespacePath = enumDef.tsFullPath
                        printer.write(
                            "globalThis.\(namespacePath).\(function.resolvedJSName) = exports.\(namespacePath).\(function.resolvedJSName);"
                        )
                    }
                    for property in enumDef.staticProperties {
                        let namespacePath = enumDef.tsFullPath
                        let exportsPath = "exports.\(namespacePath)"

                        printer.write(
                            "Object.defineProperty(globalThis.\(namespacePath), '\(property.resolvedJSName)', {"
                        )
                        printer.indent {
                            printer.write("get: () => \(exportsPath).\(property.resolvedJSName),")
                            if !property.isReadonly {
                                printer.write("set: (value) => { \(exportsPath).\(property.resolvedJSName) = value; }")
                            }
                        }
                        printer.write("});")
                    }
                }
            }

            return printer.lines
        }

        private func generateNamespaceInitializationCode(namespacePaths: Set<[String]>) -> [String] {
            let printer = CodeFragmentPrinter()
            var allUniqueNamespaces: [String] = []
            var seen = Set<String>()

            namespacePaths.forEach { namespacePath in
                namespacePath.enumerated().forEach { (index, _) in
                    let path = namespacePath[0...index].joined(separator: ".")
                    if seen.insert(path).inserted {
                        allUniqueNamespaces.append(path)
                    }
                }
            }

            allUniqueNamespaces.sorted().forEach { namespace in
                printer.write("if (typeof globalThis.\(namespace) === 'undefined') {")
                printer.indent {
                    printer.write("globalThis.\(namespace) = {};")
                }
                printer.write("}")
            }

            return printer.lines
        }

        private enum NodeDeclaration {
            case classType(ExportedClass)
            case structType(ExportedStruct)
        }

        private struct NamespaceContent {
            // The declaration this node represents
            var declaration: NodeDeclaration?

            // Contents
            var functions: [ExportedFunction] = []
            var enums: [ExportedEnum] = []
            var staticProperties: [ExportedProperty] = []

            // Output
            var functionJsLines: [(name: String, lines: [String])] = []
            var functionDtsLines: [(name: String, lines: [String])] = []
            var declarationDtsLines: [String] = []
            var enumDtsLines: [(name: String, line: String)] = []
            var staticPropertyDtsLines: [(name: String, lines: [String])] = []
            var structJsLines: [String] = []
            var propertyJsLines: [String] = []
        }

        private final class NamespaceNode {
            let name: String
            var children: [String: NamespaceNode] = [:]
            var content: NamespaceContent = NamespaceContent()

            init(name: String) {
                self.name = name
            }

            func addChild(_ childName: String) -> NamespaceNode {
                if let existing = children[childName] {
                    return existing
                }
                let newChild = NamespaceNode(name: childName)
                children[childName] = newChild
                return newChild
            }

            var classDeclaration: ExportedClass? {
                if case .classType(let klass) = content.declaration { return klass }
                return nil
            }

            var structDeclaration: ExportedStruct? {
                if case .structType(let structDef) = content.declaration { return structDef }
                return nil
            }
        }

        private func buildExportsTree(
            rootNode: NamespaceNode,
            exportedSkeletons: [ExportedSkeleton]
        ) {
            for skeleton in exportedSkeletons {
                for function in skeleton.functions where function.namespace != nil {
                    var currentNode = rootNode
                    for part in function.namespace! {
                        currentNode = currentNode.addChild(part)
                    }
                    currentNode.content.functions.append(function)
                }

                for klass in skeleton.classes {
                    var currentNode = rootNode
                    for part in klass.tsPathComponents {
                        currentNode = currentNode.addChild(part)
                    }
                    currentNode.content.declaration = .classType(klass)
                }

                for structDef in skeleton.structs {
                    var currentNode = rootNode
                    for part in structDef.tsPathComponents {
                        currentNode = currentNode.addChild(part)
                    }
                    currentNode.content.declaration = .structType(structDef)
                }

                for enumDef in skeleton.enums where enumDef.resolvedJSNamespace != nil && enumDef.enumType != .namespace
                {
                    var currentNode = rootNode
                    for part in enumDef.resolvedJSNamespace! {
                        currentNode = currentNode.addChild(part)
                    }
                    currentNode.content.enums.append(enumDef)
                }

                for enumDef in skeleton.enums where enumDef.enumType == .namespace {
                    for property in enumDef.staticProperties {
                        var currentNode = rootNode
                        for part in enumDef.tsPathComponents {
                            currentNode = currentNode.addChild(part)
                        }
                        currentNode.content.staticProperties.append(property)
                    }
                    for function in enumDef.staticMethods {
                        var currentNode = rootNode
                        for part in enumDef.tsPathComponents {
                            currentNode = currentNode.addChild(part)
                        }
                        currentNode.content.functions.append(function)
                    }
                }
            }
        }

        fileprivate func buildHierarchicalExportsType(
            exportedSkeletons: [ExportedSkeleton],
            renderClassEntry: (ExportedClass) -> [String],
            renderStructEntry: (ExportedStruct) -> [String],
            renderFunctionEntry: (ExportedFunction) -> [String],
            renderPropertyEntry: (ExportedProperty) -> [String]
        ) -> [String] {
            let printer = CodeFragmentPrinter()
            let rootNode = NamespaceNode(name: "")

            buildExportsTree(rootNode: rootNode, exportedSkeletons: exportedSkeletons)

            for (_, node) in rootNode.children {
                populateTypeScriptExportLines(
                    node: node,
                    renderClassEntry: renderClassEntry,
                    renderStructEntry: renderStructEntry,
                    renderFunctionEntry: renderFunctionEntry,
                    renderPropertyEntry: renderPropertyEntry
                )
            }

            printExportsTypeHierarchy(node: rootNode, printer: printer)

            return printer.lines
        }

        private func populateTypeScriptExportLines(
            node: NamespaceNode,
            renderClassEntry: (ExportedClass) -> [String],
            renderStructEntry: (ExportedStruct) -> [String],
            renderFunctionEntry: (ExportedFunction) -> [String],
            renderPropertyEntry: (ExportedProperty) -> [String]
        ) {
            for function in node.content.functions {
                node.content.functionDtsLines.append((function.resolvedJSName, renderFunctionEntry(function)))
            }

            switch node.content.declaration {
            case .classType(let klass):
                node.content.declarationDtsLines = renderClassEntry(klass)
            case .structType(let structDef):
                node.content.declarationDtsLines = renderStructEntry(structDef)
            case nil:
                break
            }

            for property in node.content.staticProperties {
                node.content.staticPropertyDtsLines.append((property.resolvedJSName, renderPropertyEntry(property)))
            }

            for enumDef in node.content.enums {
                node.content.enumDtsLines.append(
                    (enumDef.resolvedJSName, "\(enumDef.resolvedJSName): \(enumDef.objectTypeName)")
                )
            }

            for (_, childNode) in node.children {
                populateTypeScriptExportLines(
                    node: childNode,
                    renderClassEntry: renderClassEntry,
                    renderStructEntry: renderStructEntry,
                    renderFunctionEntry: renderFunctionEntry,
                    renderPropertyEntry: renderPropertyEntry
                )
            }
        }

        fileprivate func buildHierarchicalExportsObject(
            exportedSkeletons: [ExportedSkeleton],
            intrinsicRegistry: JSIntrinsicRegistry,
            renderFunctionImpl: (ExportedFunction) throws -> [String],
            renderStructImpl: (ExportedStruct) throws -> [String]
        ) throws -> [String] {
            let printer = CodeFragmentPrinter()
            let rootNode = NamespaceNode(name: "")

            buildExportsTree(rootNode: rootNode, exportedSkeletons: exportedSkeletons)

            try populateJavaScriptExportLines(
                node: rootNode,
                renderFunctionImpl: renderFunctionImpl,
                renderStructImpl: renderStructImpl
            )

            try populatePropertyImplementations(
                node: rootNode,
                intrinsicRegistry: intrinsicRegistry
            )

            printExportsObjectHierarchy(node: rootNode, printer: printer)

            return printer.lines
        }

        private func populateJavaScriptExportLines(
            node: NamespaceNode,
            renderFunctionImpl: (ExportedFunction) throws -> [String],
            renderStructImpl: (ExportedStruct) throws -> [String]
        ) throws {
            for function in node.content.functions {
                let impl = try renderFunctionImpl(function)
                node.content.functionJsLines.append((function.resolvedJSName, impl))
            }

            switch node.content.declaration {
            case .structType(let structDef):
                node.content.structJsLines = try renderStructImpl(structDef)
            case .classType, nil: break
            }

            for (_, childNode) in node.children {
                try populateJavaScriptExportLines(
                    node: childNode,
                    renderFunctionImpl: renderFunctionImpl,
                    renderStructImpl: renderStructImpl
                )
            }
        }

        private func populatePropertyImplementations(
            node: NamespaceNode,
            intrinsicRegistry: JSIntrinsicRegistry
        ) throws {
            for property in node.content.staticProperties {
                // Generate getter
                let getterThunkBuilder = ExportedThunkBuilder(
                    effects: Effects(isAsync: false, isThrows: false),
                    intrinsicRegistry: intrinsicRegistry
                )
                let getterReturnExpr = try getterThunkBuilder.call(
                    abiName: property.getterAbiName(),
                    returnType: property.type
                )

                let getterPrinter = CodeFragmentPrinter()
                getterPrinter.write("get \(property.resolvedJSName)() {")
                getterPrinter.indent {
                    getterPrinter.write(contentsOf: getterThunkBuilder.body)
                    if let returnExpr = getterReturnExpr {
                        getterPrinter.write("return \(returnExpr);")
                    }
                }
                getterPrinter.write("},")

                var propertyLines = getterPrinter.lines

                // Generate setter if not readonly
                if !property.isReadonly {
                    let setterThunkBuilder = ExportedThunkBuilder(
                        effects: Effects(isAsync: false, isThrows: false),
                        intrinsicRegistry: intrinsicRegistry
                    )
                    try setterThunkBuilder.lowerParameter(
                        param: Parameter(label: "value", name: "value", type: property.type)
                    )
                    _ = try setterThunkBuilder.call(
                        abiName: property.setterAbiName(),
                        returnType: BridgeType.void
                    )

                    let setterPrinter = CodeFragmentPrinter()
                    setterPrinter.write("set \(property.resolvedJSName)(\(setterThunkBuilder.parameterList)) {")
                    setterPrinter.indent {
                        setterPrinter.write(contentsOf: setterThunkBuilder.body)
                    }
                    setterPrinter.write("},")

                    propertyLines.append(contentsOf: setterPrinter.lines)
                }

                node.content.propertyJsLines.append(contentsOf: propertyLines)
            }

            // Recursively process child nodes
            for (_, childNode) in node.children {
                try populatePropertyImplementations(
                    node: childNode,
                    intrinsicRegistry: intrinsicRegistry
                )
            }
        }

        private func hasExportContent(node: NamespaceNode) -> Bool {
            let content = node.content
            switch content.declaration {
            case .classType:
                return true
            case .structType(let structDef):
                if structDef.constructor != nil
                    || structDef.properties.contains(where: \.isStatic)
                    || structDef.methods.contains(where: \.effects.isStatic)
                {
                    return true
                }
            case nil:
                break
            }
            if !content.enums.isEmpty || !content.functions.isEmpty || !content.staticProperties.isEmpty {
                return true
            }
            return node.children.values.contains(where: { hasExportContent(node: $0) })
        }

        private func printExportsTypeHierarchy(node: NamespaceNode, printer: CodeFragmentPrinter) {
            for (childName, childNode) in node.children.sorted(by: { $0.key < $1.key }) {
                guard hasExportContent(node: childNode) else { continue }
                printer.write("\(childName): {")
                printer.indent {
                    printer.write(lines: childNode.content.declarationDtsLines)

                    for (_, line) in childNode.content.enumDtsLines.sorted(by: { $0.name < $1.name }) {
                        printer.write(line)
                    }

                    for (_, lines) in childNode.content.staticPropertyDtsLines.sorted(by: { $0.name < $1.name }) {
                        printer.write(lines: lines)
                    }

                    for (_, lines) in childNode.content.functionDtsLines.sorted(by: { $0.name < $1.name }) {
                        for line in lines {
                            printer.write(line)
                        }
                    }

                    printExportsTypeHierarchy(node: childNode, printer: printer)
                }
                printer.write("},")
            }
        }

        private func printExportsObjectHierarchy(
            node: NamespaceNode,
            printer: CodeFragmentPrinter
        ) {
            for (childName, childNode) in node.children.sorted(by: { $0.key < $1.key }) {
                guard hasExportContent(node: childNode) else { continue }
                if case .classType = childNode.content.declaration {
                    let body = CodeFragmentPrinter()
                    writeExportsObjectBody(node: childNode, into: body)
                    if body.lines.isEmpty {
                        printer.write("\(childName),")
                    } else {
                        printer.write("\(childName): Object.assign(\(childName), {")
                        printer.indent {
                            printer.write(lines: body.lines)
                        }
                        printer.write("}),")
                    }
                } else {
                    printer.write("\(childName): {")
                    printer.indent {
                        writeExportsObjectBody(node: childNode, into: printer)
                    }
                    printer.write("},")
                }
            }
        }

        private func writeExportsObjectBody(node: NamespaceNode, into printer: CodeFragmentPrinter) {
            printer.write(lines: node.content.structJsLines)

            for enumDef in node.content.enums.sorted(by: { $0.name < $1.name }) {
                printer.write("\(enumDef.resolvedJSName): \(enumDef.valuesName),")
            }

            // Print function and property implementations
            printer.write(lines: node.content.propertyJsLines)
            for (name, lines) in node.content.functionJsLines.sorted(by: { $0.name < $1.name }) {
                var modifiedLines = lines
                if !modifiedLines.isEmpty {
                    modifiedLines[0] = "\(name): " + modifiedLines[0]
                    modifiedLines[modifiedLines.count - 1] += ","
                }
                printer.write(lines: modifiedLines)
            }

            printExportsObjectHierarchy(node: node, printer: printer)
        }

        /// Generates TypeScript declarations for all namespaces
        ///
        /// This function enables properly grouping all Swift code within given namespaces
        /// regardless of location in Swift input files. It uses a tree-based structure to
        /// properly create unique namespace declarations that avoid namespace duplication in TS and generate
        /// predictable declarations in sorted order.
        ///
        /// The function collects all namespaced items (functions, classes, enums) from the
        /// exported skeletons and builds a hierarchical namespace tree. It then traverses
        /// this tree to generate TypeScript namespace declarations that mirror the Swift
        /// namespace structure.
        /// - Parameters:
        ///   - exportedSkeletons: Exported Swift structures to generate namespaces for
        ///   - renderTSSignatureCallback: closure to generate TS signature that aligns with rest of codebase
        /// - Returns: Array of TypeScript declaration lines defining the global namespace structure
        func namespaceDeclarations(
            exportedSkeletons: [ExportedSkeleton],
            renderTSSignatureCallback: @escaping ([Parameter], BridgeType, Effects) -> String,
            renderDocCallback: @escaping (String?, [Parameter]) -> [String],
            renderStructInterface: @escaping (ExportedStruct) -> [String],
            renderClassDeclaration: @escaping (ExportedClass) -> [String]
        ) -> [String] {
            let printer = CodeFragmentPrinter()

            let globalSkeletons = exportedSkeletons.filter { $0.exposeToGlobal }
            let nonGlobalSkeletons = exportedSkeletons.filter { !$0.exposeToGlobal }

            if !globalSkeletons.isEmpty {
                let globalRootNode = NamespaceNode(name: "")
                buildExportsTree(rootNode: globalRootNode, exportedSkeletons: globalSkeletons)

                if !globalRootNode.children.isEmpty {
                    printer.write("export {};")
                    printer.nextLine()
                    printer.write("declare global {")
                    printer.indent()
                    generateNamespaceDeclarationsForNode(
                        node: globalRootNode,
                        inNamespaceScope: false,
                        printer: printer,
                        exposeToGlobal: true,
                        exportedSkeletons: exportedSkeletons,
                        renderTSSignatureCallback: renderTSSignatureCallback,
                        renderDocCallback: renderDocCallback,
                        renderStructInterface: renderStructInterface,
                        renderClassDeclaration: renderClassDeclaration
                    )
                    printer.unindent()
                    printer.write("}")
                    printer.nextLine()
                }
            }

            if !nonGlobalSkeletons.isEmpty {
                let localRootNode = NamespaceNode(name: "")
                buildExportsTree(rootNode: localRootNode, exportedSkeletons: nonGlobalSkeletons)

                if !localRootNode.children.isEmpty {
                    generateNamespaceDeclarationsForNode(
                        node: localRootNode,
                        inNamespaceScope: false,
                        printer: printer,
                        exposeToGlobal: false,
                        exportedSkeletons: exportedSkeletons,
                        renderTSSignatureCallback: renderTSSignatureCallback,
                        renderDocCallback: renderDocCallback,
                        renderStructInterface: renderStructInterface,
                        renderClassDeclaration: renderClassDeclaration
                    )
                }
            }

            return printer.lines
        }

        private func generateNamespaceDeclarationsForNode(
            node: NamespaceNode,
            inNamespaceScope: Bool,
            printer: CodeFragmentPrinter,
            exposeToGlobal: Bool,
            exportedSkeletons: [ExportedSkeleton],
            renderTSSignatureCallback: @escaping ([Parameter], BridgeType, Effects) -> String,
            renderDocCallback: @escaping (String?, [Parameter]) -> [String],
            renderStructInterface: @escaping (ExportedStruct) -> [String],
            renderClassDeclaration: @escaping (ExportedClass) -> [String]
        ) {
            func hasContent(node: NamespaceNode) -> Bool {
                // Enums and structs are always included
                if !node.content.enums.isEmpty
                    || node.children.values.contains(where: { $0.structDeclaration != nil })
                {
                    return true
                }

                // When exposeToGlobal is true, classes, functions, and properties are included
                if exposeToGlobal {
                    if node.children.values.contains(where: { $0.classDeclaration != nil })
                        || !node.content.functions.isEmpty
                        || !node.content.staticProperties.isEmpty
                    {
                        return true
                    }
                }

                // Check if any child has content
                for (_, childNode) in node.children {
                    if hasContent(node: childNode) {
                        return true
                    }
                }

                return false
            }

            func generateNamespaceDeclarations(node: NamespaceNode) {
                let sortedChildren = node.children.sorted { $0.key < $1.key }

                for (childName, childNode) in sortedChildren {
                    if inNamespaceScope {
                        if exposeToGlobal, let klass = childNode.classDeclaration {
                            printer.write(lines: renderClassDeclaration(klass))
                        }
                        if let structDef = childNode.structDeclaration {
                            printer.write(lines: renderStructInterface(structDef))
                        }
                    }

                    // Skip empty namespaces
                    guard hasContent(node: childNode) else {
                        continue
                    }

                    let exportKeyword = exposeToGlobal ? "" : "export "
                    printer.write("\(exportKeyword)namespace \(childName) {")
                    printer.indent()

                    // Generate enum definitions within declare global namespace
                    let sortedEnums = childNode.content.enums.sorted { $0.name < $1.name }
                    for enumDefinition in sortedEnums {
                        printer.write(lines: renderDocCallback(enumDefinition.documentation, []))
                        let style: EnumEmitStyle = enumDefinition.emitStyle
                        let enumValuesName = enumDefinition.valuesName
                        switch enumDefinition.enumType {
                        case .simple:
                            switch style {
                            case .tsEnum:
                                printer.write("enum \(enumDefinition.resolvedJSName) {")
                                printer.indent {
                                    for (index, enumCase) in enumDefinition.cases.enumerated() {
                                        let caseName = enumCase.name.capitalizedFirstLetter
                                        printer.write("\(caseName) = \(index),")
                                    }
                                }
                                printer.write("}")
                            case .const:
                                printer.write("const \(enumValuesName): {")
                                printer.indent {
                                    for (index, enumCase) in enumDefinition.cases.enumerated() {
                                        let caseName = enumCase.name.capitalizedFirstLetter
                                        printer.write("readonly \(caseName): \(index);")
                                    }
                                }
                                printer.write("};")
                                printer.write(
                                    "type \(enumDefinition.resolvedJSName)Tag = typeof \(enumValuesName)[keyof typeof \(enumValuesName)];"
                                )
                            }
                        case .rawValue:
                            guard let rawType = enumDefinition.rawType else { continue }
                            switch style {
                            case .tsEnum:
                                printer.write("enum \(enumDefinition.resolvedJSName) {")
                                printer.indent {
                                    for (index, enumCase) in enumDefinition.cases.enumerated() {
                                        let caseName = enumCase.name.capitalizedFirstLetter
                                        let value = enumCase.jsValue(
                                            rawType: rawType,
                                            index: index
                                        )
                                        printer.write("\(caseName) = \(value),")
                                    }
                                }
                                printer.write("}")
                            case .const:
                                printer.write("const \(enumValuesName): {")
                                printer.indent {
                                    for (index, enumCase) in enumDefinition.cases.enumerated() {
                                        let caseName = enumCase.name.capitalizedFirstLetter
                                        let value = enumCase.jsValue(
                                            rawType: rawType,
                                            index: index
                                        )
                                        printer.write("readonly \(caseName): \(value);")
                                    }
                                }
                                printer.write("};")
                                printer.write(
                                    "type \(enumDefinition.resolvedJSName)Tag = typeof \(enumValuesName)[keyof typeof \(enumValuesName)];"
                                )
                            }
                        case .associatedValue:
                            printer.write("const \(enumValuesName): {")
                            printer.indent {
                                printer.write("readonly Tag: {")
                                printer.indent {
                                    for (caseIndex, enumCase) in enumDefinition.cases.enumerated() {
                                        let caseName = enumCase.name.capitalizedFirstLetter
                                        printer.write("readonly \(caseName): \(caseIndex);")
                                    }
                                }
                                printer.write("};")
                            }
                            printer.write("};")

                            var unionParts: [String] = []
                            for enumCase in enumDefinition.cases {
                                if enumCase.associatedValues.isEmpty {
                                    unionParts.append(
                                        "{ tag: typeof \(enumValuesName).Tag.\(enumCase.name.capitalizedFirstLetter) }"
                                    )
                                } else {
                                    var fields: [String] = [
                                        "tag: typeof \(enumValuesName).Tag.\(enumCase.name.capitalizedFirstLetter)"
                                    ]
                                    for (associatedValueIndex, associatedValue) in enumCase.associatedValues
                                        .enumerated()
                                    {
                                        let prop = associatedValue.label ?? "param\(associatedValueIndex)"
                                        fields.append(
                                            "\(prop): \(BridgeJSLink.resolveTypeScriptType(associatedValue.type, exportedSkeletons: exportedSkeletons))"
                                        )
                                    }
                                    unionParts.append("{ \(fields.joined(separator: "; ")) }")
                                }
                            }
                            let unionTypeName =
                                enumDefinition.emitStyle == .tsEnum
                                ? enumDefinition.resolvedJSName : "\(enumDefinition.resolvedJSName)Tag"
                            printer.write("type \(unionTypeName) =")
                            printer.write("  " + unionParts.joined(separator: " | "))
                        case .namespace:
                            continue
                        }
                    }

                    // Only include functions and properties when exposeToGlobal is true
                    if exposeToGlobal {
                        let sortedFunctions = childNode.content.functions.sorted {
                            $0.resolvedJSName < $1.resolvedJSName
                        }
                        for function in sortedFunctions {
                            let signature =
                                "function \(function.resolvedJSName)\(renderTSSignatureCallback(function.parameters, function.returnType, function.effects));"
                            printer.write(lines: renderDocCallback(function.documentation, function.parameters))
                            printer.write(signature)
                        }
                        let sortedProperties = childNode.content.staticProperties.sorted {
                            $0.resolvedJSName < $1.resolvedJSName
                        }
                        for property in sortedProperties {
                            let readonly = property.isReadonly ? "var " : "let "
                            printer.write(lines: renderDocCallback(property.documentation, []))
                            printer.write(
                                "\(readonly)\(property.resolvedJSName): \(BridgeJSLink.resolveTypeScriptType(property.type, exportedSkeletons: exportedSkeletons));"
                            )
                        }
                    }

                    generateNamespaceDeclarationsForNode(
                        node: childNode,
                        inNamespaceScope: true,
                        printer: printer,
                        exposeToGlobal: exposeToGlobal,
                        exportedSkeletons: exportedSkeletons,
                        renderTSSignatureCallback: renderTSSignatureCallback,
                        renderDocCallback: renderDocCallback,
                        renderStructInterface: renderStructInterface,
                        renderClassDeclaration: renderClassDeclaration
                    )

                    printer.unindent()
                    printer.write("}")
                }
            }

            generateNamespaceDeclarations(node: node)
        }
    }

    func renderImportedFunction(
        importObjectBuilder: ImportObjectBuilder,
        function: ImportedFunctionSkeleton
    ) throws {
        let jsName = function.resolvedJSName
        if function.from == nil {
            let genericClause = renderGenericClause(function.genericParameters ?? [])
            importObjectBuilder.appendDts(
                [
                    "\(renderTSPropertyName(jsName))\(genericClause)\(renderTSSignature(parameters: function.parameters, returnType: function.returnType, effects: function.effects));"
                ]
            )
        }
        let abiName = function.abiName(context: nil)
        guard intrinsicRegistry.isUsed(module: importObjectBuilder.moduleName, name: abiName) else { return }

        let thunkBuilder = ImportedThunkBuilder(
            effects: function.effects,
            returnType: function.returnType,
            intrinsicRegistry: intrinsicRegistry
        )
        let genericParameters = function.genericParameterNames
        try thunkBuilder.liftParametersAndGenericTypeIds(
            function.parameters,
            genericParameters: genericParameters
        )
        let calleeExpr = try importedModuleRegistry.memberExpression(
            swiftModuleName: importObjectBuilder.moduleName,
            from: function.from,
            memberName: jsName
        )

        try thunkBuilder.call(calleeExpr: calleeExpr)
        let funcLines = thunkBuilder.renderFunction(name: abiName)
        importObjectBuilder.assignToImportObject(name: abiName, function: funcLines)
    }

    func renderImportedGlobalGetter(
        importObjectBuilder: ImportObjectBuilder,
        getter: ImportedGetterSkeleton
    ) throws {
        let jsName = getter.resolvedJSName
        let abiName = getter.abiName(context: nil)
        if getter.from == nil {
            importObjectBuilder.appendDts(
                ["readonly \(renderTSPropertyName(jsName)): \(resolveTypeScriptType(getter.type));"]
            )
        }
        guard intrinsicRegistry.isUsed(module: importObjectBuilder.moduleName, name: abiName) else { return }

        let thunkBuilder = ImportedThunkBuilder(
            effects: Effects(isAsync: false, isThrows: true),
            returnType: getter.type,
            intrinsicRegistry: intrinsicRegistry
        )
        let accessExpr = try importedModuleRegistry.memberExpression(
            swiftModuleName: importObjectBuilder.moduleName,
            from: getter.from,
            memberName: jsName
        )
        try thunkBuilder.getImportProperty(
            accessExpr: accessExpr,
            returnType: getter.type
        )
        let funcLines = thunkBuilder.renderFunction(name: abiName)
        importObjectBuilder.assignToImportObject(name: abiName, function: funcLines)
    }

    func renderImportedType(
        importObjectBuilder: ImportObjectBuilder,
        type: ImportedTypeSkeleton
    ) throws {
        let module = importObjectBuilder.moduleName
        if let constructor = type.constructor,
            intrinsicRegistry.isUsed(module: module, name: constructor.abiName(context: type))
        {
            try renderImportedConstructor(
                importObjectBuilder: importObjectBuilder,
                type: type,
                constructor: constructor
            )
        }
        for getter in type.getters {
            let getterAbiName = getter.abiName(context: type)
            guard intrinsicRegistry.isUsed(module: module, name: getterAbiName) else { continue }
            let (js, dts) = try renderImportedGetter(
                getter: getter,
                abiName: getterAbiName,
                emitCall: { thunkBuilder in
                    return try thunkBuilder.callPropertyGetter(name: getter.resolvedJSName)
                }
            )
            importObjectBuilder.assignToImportObject(name: getterAbiName, function: js)
            importObjectBuilder.appendDts(dts)
        }

        for setter in type.setters {
            let setterAbiName = setter.abiName(context: type)
            guard intrinsicRegistry.isUsed(module: module, name: setterAbiName) else { continue }
            let (js, dts) = try renderImportedSetter(
                setter: setter,
                abiName: setterAbiName,
                emitCall: { thunkBuilder in
                    try thunkBuilder.liftParameter(
                        param: Parameter(label: nil, name: "newValue", type: setter.type)
                    )
                    thunkBuilder.callPropertySetter(name: setter.resolvedJSName)
                }
            )
            importObjectBuilder.assignToImportObject(name: setterAbiName, function: js)
            importObjectBuilder.appendDts(dts)
        }
        for method in type.staticMethods {
            let abiName = method.abiName(context: type, operation: "static")
            guard intrinsicRegistry.isUsed(module: module, name: abiName) else { continue }
            let (js, dts) = try renderImportedStaticMethod(
                swiftModuleName: importObjectBuilder.moduleName,
                context: type,
                method: method
            )
            importObjectBuilder.assignToImportObject(name: abiName, function: js)
            importObjectBuilder.appendDts(dts)
        }
        if type.from == nil, type.constructor != nil || !type.staticMethods.isEmpty {
            let dtsPrinter = CodeFragmentPrinter()
            dtsPrinter.write("\(type.name): {")
            dtsPrinter.indent {
                if let constructor = type.constructor {
                    let returnType = BridgeType.jsObject(type.name)
                    let genericClause = renderGenericClause(constructor.genericParameters ?? [])
                    dtsPrinter.write(
                        "new\(genericClause)\(renderTSSignature(parameters: constructor.parameters, returnType: returnType, effects: Effects(isAsync: false, isThrows: false)));"
                    )
                }
                for method in type.staticMethods {
                    let methodName = method.resolvedJSName
                    let genericClause = renderGenericClause(method.genericParameters ?? [])
                    let signature =
                        "\(renderTSPropertyName(methodName))\(genericClause)\(renderTSSignature(parameters: method.parameters, returnType: method.returnType, effects: method.effects));"
                    dtsPrinter.write(signature)
                }
            }
            dtsPrinter.write("}")
            importObjectBuilder.appendDts(dtsPrinter.lines)
        }
        for method in type.methods {
            let abiName = method.abiName(context: type)
            guard intrinsicRegistry.isUsed(module: module, name: abiName) else { continue }
            let (js, dts) = try renderImportedMethod(context: type, method: method)
            importObjectBuilder.assignToImportObject(name: abiName, function: js)
            importObjectBuilder.appendDts(dts)
        }
    }

    func renderImportedConstructor(
        importObjectBuilder: ImportObjectBuilder,
        type: ImportedTypeSkeleton,
        constructor: ImportedConstructorSkeleton
    ) throws {
        let thunkBuilder = ImportedThunkBuilder(
            effects: Effects(isAsync: false, isThrows: true),
            returnType: BridgeType.jsObject(type.name),
            intrinsicRegistry: intrinsicRegistry
        )
        try thunkBuilder.liftParametersAndGenericTypeIds(
            constructor.parameters,
            genericParameters: constructor.genericParameterNames
        )
        let ctorExpr = try importedModuleRegistry.memberExpression(
            swiftModuleName: importObjectBuilder.moduleName,
            from: type.from,
            memberName: type.resolvedJSName
        )
        try thunkBuilder.callConstructor(
            ctorExpr: ctorExpr,
            swiftTypeName: type.name
        )
        let abiName = constructor.abiName(context: type)
        let funcLines = thunkBuilder.renderFunction(name: abiName)
        importObjectBuilder.assignToImportObject(name: abiName, function: funcLines)
    }

    func renderImportedGetter(
        getter: ImportedGetterSkeleton,
        abiName: String,
        emitCall: (ImportedThunkBuilder) throws -> Void
    ) throws -> (js: [String], dts: [String]) {
        let thunkBuilder = ImportedThunkBuilder(
            effects: Effects(isAsync: false, isThrows: true),
            returnType: getter.type,
            intrinsicRegistry: intrinsicRegistry
        )
        thunkBuilder.liftSelf()
        try emitCall(thunkBuilder)
        let funcLines = thunkBuilder.renderFunction(name: abiName)
        return (funcLines, [])
    }

    func renderImportedSetter(
        setter: ImportedSetterSkeleton,
        abiName: String,
        emitCall: (ImportedThunkBuilder) throws -> Void
    ) throws -> (js: [String], dts: [String]) {
        let thunkBuilder = ImportedThunkBuilder(
            effects: Effects(isAsync: false, isThrows: true),
            returnType: .void,
            intrinsicRegistry: intrinsicRegistry
        )
        thunkBuilder.liftSelf()
        try emitCall(thunkBuilder)
        let funcLines = thunkBuilder.renderFunction(name: abiName)
        return (funcLines, [])
    }

    func renderImportedStaticMethod(
        swiftModuleName: String,
        context: ImportedTypeSkeleton,
        method: ImportedFunctionSkeleton
    ) throws -> (js: [String], dts: [String]) {
        let thunkBuilder = ImportedThunkBuilder(
            effects: method.effects,
            returnType: method.returnType,
            intrinsicRegistry: intrinsicRegistry
        )
        try thunkBuilder.liftParametersAndGenericTypeIds(
            method.parameters,
            genericParameters: method.genericParameterNames
        )
        let constructorExpr = try importedModuleRegistry.memberExpression(
            swiftModuleName: swiftModuleName,
            from: context.from,
            memberName: context.resolvedJSName
        )

        try thunkBuilder.callStaticMethod(on: constructorExpr, name: method.resolvedJSName)
        let funcLines = thunkBuilder.renderFunction(name: method.abiName(context: context, operation: "static"))
        return (funcLines, [])
    }

    func renderImportedMethod(
        context: ImportedTypeSkeleton,
        method: ImportedFunctionSkeleton
    ) throws -> (js: [String], dts: [String]) {
        let thunkBuilder = ImportedThunkBuilder(
            effects: method.effects,
            returnType: method.returnType,
            intrinsicRegistry: intrinsicRegistry
        )
        thunkBuilder.liftSelf()
        let genericParameters = method.genericParameterNames
        try thunkBuilder.liftParametersAndGenericTypeIds(
            method.parameters,
            genericParameters: genericParameters
        )

        try thunkBuilder.callMethod(name: method.resolvedJSName)
        let funcLines = thunkBuilder.renderFunction(name: method.abiName(context: context))
        return (funcLines, [])
    }

    func renderProtocolProperty(
        importObjectBuilder: ImportObjectBuilder,
        protocol: ExportedProtocol,
        property: ExportedProtocolProperty
    ) throws {
        let getterAbiName = ABINameGenerator.generateABIName(
            baseName: property.name,
            namespace: nil,
            staticContext: nil,
            operation: "get",
            className: `protocol`.name
        )

        if intrinsicRegistry.isUsed(module: importObjectBuilder.moduleName, name: getterAbiName) {
            let getterThunkBuilder = ImportedThunkBuilder(
                effects: Effects(isAsync: false, isThrows: true),
                returnType: property.type,
                context: .exportSwift,
                intrinsicRegistry: intrinsicRegistry
            )
            getterThunkBuilder.liftSelf()
            try getterThunkBuilder.callPropertyGetter(name: property.name)
            let getterLines = getterThunkBuilder.renderFunction(name: getterAbiName)
            importObjectBuilder.assignToImportObject(name: getterAbiName, function: getterLines)
        }

        if !property.isReadonly {
            let setterAbiName = ABINameGenerator.generateABIName(
                baseName: property.name,
                namespace: nil,
                staticContext: nil,
                operation: "set",
                className: `protocol`.name
            )
            guard intrinsicRegistry.isUsed(module: importObjectBuilder.moduleName, name: setterAbiName) else { return }
            let setterThunkBuilder = ImportedThunkBuilder(
                effects: Effects(isAsync: false, isThrows: false),
                returnType: .void,
                context: .exportSwift,
                intrinsicRegistry: intrinsicRegistry
            )
            setterThunkBuilder.liftSelf()
            try setterThunkBuilder.liftParameter(
                param: Parameter(label: nil, name: "value", type: property.type)
            )
            setterThunkBuilder.callPropertySetter(name: property.name)
            let setterLines = setterThunkBuilder.renderFunction(name: setterAbiName)
            importObjectBuilder.assignToImportObject(name: setterAbiName, function: setterLines)
        }
    }

    func renderProtocolMethod(
        importObjectBuilder: ImportObjectBuilder,
        protocol: ExportedProtocol,
        method: ExportedFunction
    ) throws {
        guard intrinsicRegistry.isUsed(module: importObjectBuilder.moduleName, name: method.abiName) else { return }
        let thunkBuilder = ImportedThunkBuilder(
            effects: method.effects,
            returnType: method.returnType,
            context: .exportSwift,
            intrinsicRegistry: intrinsicRegistry
        )
        thunkBuilder.liftSelf()
        for param in method.parameters {
            try thunkBuilder.liftParameter(param: param)
        }
        try thunkBuilder.callMethod(name: method.name)
        let funcLines = thunkBuilder.renderFunction(name: method.abiName)
        importObjectBuilder.assignToImportObject(name: method.abiName, function: funcLines)
    }
}

/// Utility enum for generating default value representations in JavaScript/TypeScript
enum DefaultValueUtils {
    enum OutputFormat {
        case javascript
        case typescript
    }

    /// Generates default value representation for JavaScript or TypeScript
    static func format(
        _ defaultValue: DefaultValue,
        as format: OutputFormat,
        resolveTypeName: (BridgeType, OutputFormat) -> String? = { _, _ in nil }
    ) -> String {
        switch defaultValue {
        case .string(let value):
            let escapedValue =
                format == .javascript
                ? escapeForJavaScript(value)
                : value  // TypeScript doesn't need escape in doc comments
            return "\"\(escapedValue)\""
        case .int(let value):
            return "\(value)"
        case .float(let value):
            return "\(value)"
        case .double(let value):
            return "\(value)"
        case .bool(let value):
            return value ? "true" : "false"
        case .null:
            return "null"
        case .enumCase(let enumName, let caseName):
            let simpleName = enumName.components(separatedBy: ".").last ?? enumName
            let jsEnumName =
                resolveTypeName(.caseEnum(enumName), format)
                ?? (format == .javascript ? "\(simpleName)\(ExportedEnum.valuesSuffix)" : simpleName)
            return "\(jsEnumName).\(caseName.capitalizedFirstLetter)"
        case .object(let className):
            return "new \(resolveTypeName(.swiftHeapObject(className), format) ?? className)()"
        case .objectWithArguments(let className, let args):
            let argStrings = args.map { arg in
                Self.format(arg, as: format, resolveTypeName: resolveTypeName)
            }
            let name = resolveTypeName(.swiftHeapObject(className), format) ?? className
            return "new \(name)(\(argStrings.joined(separator: ", ")))"
        case .structLiteral(_, let fields):
            let fieldStrings = fields.map { field in
                "\(field.name): \(Self.format(field.value, as: format, resolveTypeName: resolveTypeName))"
            }
            return "{ \(fieldStrings.joined(separator: ", ")) }"
        case .array(let elements):
            let elementStrings = elements.map { element in
                DefaultValueUtils.format(element, as: format, resolveTypeName: resolveTypeName)
            }
            return "[\(elementStrings.joined(separator: ", "))]"
        }
    }

    private static func escapeForJavaScript(_ string: String) -> String {
        return
            string
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }
}

extension BridgeJSLink {
    /// Renders the JSDoc block for an exported declaration, mapping the Swift DocC
    /// comment to `@param`/`@returns`/`@throws` and merging any default-value notes.
    /// Returns an empty array when there is nothing to document.
    fileprivate func renderJSDoc(documentation: String?, parameters: [Parameter]) -> [String] {
        let parsed = documentation.map(DocCComment.init(parsing:)) ?? DocCComment()

        let resolveTypeName = makeCodecPrintContext(printer: CodeFragmentPrinter()).defaultValueTypeName
        var tagLines: [String] = []
        for (parameter, name) in zip(parameters, parameters.uniqueJSIdentifiers) {
            let docText = parsed.parameter(named: parameter.name)
            let defaultValue = parameter.defaultValue.map {
                DefaultValueUtils.format(
                    $0,
                    as: .typescript,
                    resolveTypeName: resolveTypeName
                )
            }
            switch (docText, defaultValue) {
            case let (.some(text), .some(value)):
                tagLines.append("@param \(name) \(text) (default: \(value))")
            case let (.some(text), .none):
                tagLines.append("@param \(name) \(text)")
            case let (.none, .some(value)):
                tagLines.append("@param \(name) - Optional parameter (default: \(value))")
            case (.none, .none):
                continue
            }
        }
        if let returns = parsed.returns {
            tagLines.append(returns.isEmpty ? "@returns" : "@returns \(returns)")
        }
        if let thrown = parsed.throws {
            tagLines.append(thrown.isEmpty ? "@throws" : "@throws \(thrown)")
        }

        guard !parsed.description.isEmpty || !tagLines.isEmpty else { return [] }

        // `*/` in the doc text would prematurely close the JSDoc block comment.
        func escape(_ text: String) -> String { text.replacingOccurrences(of: "*/", with: "*\\/") }

        var lines: [String] = ["/**"]
        lines.append(contentsOf: parsed.description.map { $0.isEmpty ? " *" : " * \(escape($0))" })
        lines.append(contentsOf: tagLines.map { " * \(escape($0))" })
        lines.append(" */")
        return lines
    }
}

/// A parsed Swift DocC comment: a description block plus its `- Parameters:`,
/// `- Returns:`, and `- Throws:` field items.
private struct DocCComment {
    var description: [String] = []
    var parameters: [(name: String, text: String)] = []
    var returns: String?
    var `throws`: String?

    init() {}

    init(parsing text: String) {
        enum Target { case description, parameter(Int), returns, `throws`, none }
        var target: Target = .description

        func append(continuation line: String) {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            switch target {
            case .description: description.append(line)
            case .parameter(let index) where !trimmed.isEmpty: parameters[index].text += " \(trimmed)"
            case .returns where !trimmed.isEmpty: returns = [returns, trimmed].compactMap { $0 }.joined(separator: " ")
            case .throws where !trimmed.isEmpty:
                `throws` = [`throws`, trimmed].compactMap { $0 }.joined(separator: " ")
            default: return
            }
        }

        func addParameter(_ name: String, _ desc: String) {
            parameters.append((name: name, text: desc))
            target = .parameter(parameters.count - 1)
        }

        func isInParameterList(_ target: Target) -> Bool {
            switch target {
            case .none, .parameter: return true
            default: return false
            }
        }

        for rawLine in text.split(separator: "\n", omittingEmptySubsequences: false).map(String.init) {
            let trimmed = rawLine.trimmingCharacters(in: .whitespaces)
            if trimmed == "- Parameters:" {
                target = .none
            } else if let (name, desc) = Self.listItem(trimmed, keyword: "Parameter") {
                addParameter(name, desc)
            } else if let desc = Self.field(trimmed, keyword: "Returns") {
                returns = desc
                target = .returns
            } else if let desc = Self.field(trimmed, keyword: "Throws") {
                `throws` = desc
                target = .throws
            } else if isInParameterList(target), let (name, desc) = Self.bareItem(trimmed) {
                addParameter(name, desc)
            } else {
                append(continuation: rawLine)
            }
        }

        while description.first?.trimmingCharacters(in: .whitespaces).isEmpty == true { description.removeFirst() }
        while description.last?.trimmingCharacters(in: .whitespaces).isEmpty == true { description.removeLast() }
    }

    func parameter(named name: String) -> String? {
        parameters.first { $0.name == name }?.text
    }

    /// Matches `- Keyword name: description`.
    private static func listItem(_ line: String, keyword: String) -> (String, String)? {
        guard line.hasPrefix("- \(keyword) ") else { return nil }
        return splitNameAndDescription(String(line.dropFirst("- \(keyword) ".count)))
    }

    /// Matches `- name: description` (a sub-item of a `- Parameters:` block).
    private static func bareItem(_ line: String) -> (String, String)? {
        guard line.hasPrefix("- ") else { return nil }
        guard let (name, desc) = splitNameAndDescription(String(line.dropFirst(2))), !name.contains(" ") else {
            return nil
        }
        return (name, desc)
    }

    /// Matches `- Keyword: description`, returning the (possibly empty) description.
    private static func field(_ line: String, keyword: String) -> String? {
        if line.hasPrefix("- \(keyword): ") {
            return String(line.dropFirst("- \(keyword): ".count)).trimmingCharacters(in: .whitespaces)
        }
        return line == "- \(keyword):" ? "" : nil
    }

    private static func splitNameAndDescription(_ rest: String) -> (String, String)? {
        guard let colon = rest.firstIndex(of: ":") else { return nil }
        let name = String(rest[..<colon]).trimmingCharacters(in: .whitespaces)
        let desc = String(rest[rest.index(after: colon)...]).trimmingCharacters(in: .whitespaces)
        return name.isEmpty ? nil : (name, desc)
    }
}

struct BridgeJSLinkError: Error {
    let message: String
}

extension Parameter {
    // From: https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Lexical_grammar#reserved_words
    private static let javaScriptReservedWords: Set<String> = [
        "break", "case", "catch", "class", "const", "continue", "debugger", "default", "delete", "do", "else",
        "export", "extends", "false", "finally", "for", "function", "if", "import", "in", "instanceof", "new",
        "null", "return", "super", "switch", "this", "throw", "true", "try", "typeof", "var", "void", "while",
        "with", "let", "static", "yield", "await", "enum", "implements", "interface", "package", "private",
        "protected", "public", "arguments", "eval",
    ]

    fileprivate var escapedJSIdentifier: String {
        Self.javaScriptReservedWords.contains(name) ? "_\(name)" : name
    }
}

extension [Parameter] {
    fileprivate var uniqueJSIdentifiers: [String] {
        var names: [String] = []
        for parameter in self {
            let escapedName = parameter.escapedJSIdentifier
            var name = escapedName
            var suffix = 1
            while names.contains(name) {
                name = escapedName + suffix.description
                suffix += 1
            }
            names.append(name)
        }
        return names
    }
}

extension ClosureSignature {
    fileprivate func renderTSFunctionType(renderType: (BridgeType) -> String) -> String {
        let renderedParameters = parameters.enumerated().map { index, parameter in
            "arg\(index): \(renderType(parameter))"
        }.joined(separator: ", ")
        let renderedReturnType = renderType(returnType)
        let returnTypeWithEffect = isAsync ? "Promise<\(renderedReturnType)>" : renderedReturnType
        return "(\(renderedParameters)) => \(returnTypeWithEffect)"
    }
}

extension BridgeType {
    var tsType: String {
        switch self {
        case .void:
            return "void"
        case .string:
            return "string"
        case .integer(let t):
            return t.tsTypeName
        case .float:
            return "number"
        case .double:
            return "number"
        case .bool:
            return "boolean"
        case .jsObject(let name):
            if let name, let tsName = Self.jsTypedArrayTSNames[name] {
                return tsName
            }
            return name ?? "any"
        case .jsUniqueRef(let name):
            return name ?? "any"
        case .jsValue:
            return "any"
        case .swiftHeapObject(let name):
            return name
        case .unsafePointer:
            return "number"
        case .nullable(let wrappedType, let kind):
            return "\(wrappedType.tsType) | \(kind.absenceLiteral)"
        case .caseEnum(let name):
            return "\(name)Tag"
        case .rawValueEnum(let name, _):
            return "\(name)Tag"
        case .associatedValueEnum(let name):
            return "\(name)Tag"
        case .swiftStruct(let name):
            return name
        case .namespaceEnum(let name):
            return name
        case .swiftProtocol(let name):
            return name
        case .closure(let signature, _):
            return signature.renderTSFunctionType { $0.tsType }
        case .array(let elementType):
            let inner = elementType.tsType
            if inner.contains("|") || inner.contains("=>") {
                return "(\(inner))[]"
            }
            return "\(inner)[]"
        case .dictionary(let valueType):
            return "Record<string, \(valueType.tsType)>"
        case .alias(_, let underlying):
            return underlying.tsType
        case .generic(let name):
            return name
        }
    }

    /// Maps JSTypedArray Swift typealias names to their JavaScript TypedArray constructor names.
    private static let jsTypedArrayTSNames: [String: String] = [
        "JSInt8Array": "Int8Array",
        "JSUint8Array": "Uint8Array",
        "JSInt16Array": "Int16Array",
        "JSUint16Array": "Uint16Array",
        "JSInt32Array": "Int32Array",
        "JSUint32Array": "Uint32Array",
        "JSFloat32Array": "Float32Array",
        "JSFloat64Array": "Float64Array",
    ]
}

extension WasmCoreType {
    fileprivate var placeholderValue: String {
        switch self {
        // A Wasm `i64` return is a JavaScript `BigInt`, so the error-path placeholder
        // must be a BigInt literal rather than a plain number.
        case .i64: return "0n"
        case .i32, .f32, .f64, .pointer: return "0"
        }
    }
}

/// The statements of `addImports` that define the functions of the `bjs` import module.
///
/// Each import is rendered on demand, only when the linked module imports it or other rendered
/// glue references it (see ``JSIntrinsicRegistry/referenceBJSImport(_:)``), so that the helpers
/// its rendering registers are also left out when it isn't needed.
struct BJSImportDefinitions: ~Copyable {
    private enum Entry {
        case statement(String)
        case bjsImport(name: String, renderValue: (CodeFragmentPrinter) throws -> Void)
    }

    private var entries: [Entry] = []

    /// Adds a statement that is always emitted.
    mutating func write(_ statement: String) {
        entries.append(.statement(statement))
    }

    /// Adds the import `bjs[name]`, whose value `renderValue` prints when it is needed.
    mutating func define(_ name: String, renderValue: @escaping (CodeFragmentPrinter) throws -> Void) {
        entries.append(.bjsImport(name: name, renderValue: renderValue))
    }

    /// Renders the statements and the definitions of the needed imports in the order they were added,
    /// except that definitions only referenced by glue rendered after them come last.
    consuming func render(registry: JSIntrinsicRegistry) throws -> [String] {
        var lines: [String] = []
        func emit(_ name: String, _ renderValue: (CodeFragmentPrinter) throws -> Void) throws {
            let printer = CodeFragmentPrinter()
            try renderValue(printer)
            var value = printer.lines
            value[0] = "bjs[\"\(name)\"] = \(value[0])"
            lines += value
        }
        // The definitions left out so far, which glue rendered later may still reference; a later
        // definition of a name overrides an earlier one
        var skipped: [String: (CodeFragmentPrinter) throws -> Void] = [:]
        for entry in entries {
            switch entry {
            case .statement(let statement):
                lines.append(statement)
            case .bjsImport(let name, let renderValue):
                guard registry.isUsed(module: "bjs", name: name) || registry.isReferencedBJSImport(name)
                else {
                    skipped[name] = renderValue
                    continue
                }
                skipped[name] = nil
                try emit(name, renderValue)
            }
        }
        // Glue can reference imports defined before it: the closure imports reference the
        // `swift_js_return_optional_*` ones. Defining those after the closures would avoid this loop, but
        // would reorder the unfiltered output. Rendering a definition here can reference further imports,
        // which are appended to the references this loop walks.
        var next = 0
        while next < registry.referencedBJSImports.count {
            let name = registry.referencedBJSImports[next]
            next += 1
            if let renderValue = skipped.removeValue(forKey: name) {
                try emit(name, renderValue)
            }
        }
        return lines
    }
}
