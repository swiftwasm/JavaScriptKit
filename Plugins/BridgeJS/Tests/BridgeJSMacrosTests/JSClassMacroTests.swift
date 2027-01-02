import SwiftDiagnostics
import SwiftSyntax
import SwiftSyntaxMacroExpansion
import SwiftSyntaxMacrosGenericTestSupport
import Testing
import BridgeJSMacros

@Suite struct JSClassMacroTests {
    private let indentationWidth: Trivia = .spaces(4)
    private let macroSpecs: [String: MacroSpec] = [
        "JSClass": MacroSpec(
            type: JSClassMacro.self,
            conformances: ["_JSBridgedClass", "BridgedSwiftGenericBridgeable"]
        )
    ]

    @Test func emptyStruct() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass {
            }
            """,
            expandedSource: """
                struct MyClass {

                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth,
        )
    }

    @Test func structWithExistingJSObject() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass {
                let jsObject: JSObject
            }
            """,
            expandedSource: """
                struct MyClass {
                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func structWithExistingInit() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass {
                init(unsafelyWrapping jsObject: JSObject) {
                    self.jsObject = jsObject
                }
            }
            """,
            expandedSource: """
                struct MyClass {
                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }

                    let jsObject: JSObject
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func structWithBothExisting() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass {
                let jsObject: JSObject

                init(unsafelyWrapping jsObject: JSObject) {
                    self.jsObject = jsObject
                }
            }
            """,
            expandedSource: """
                struct MyClass {
                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func structWithMembers() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass {
                var name: String
            }
            """,
            expandedSource: """
                struct MyClass {
                    var name: String

                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func _class() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            class MyClass {
            }
            """,
            expandedSource: """
                class MyClass {
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "@JSClass can only be applied to structs.",
                    line: 1,
                    column: 1,
                    notes: [
                        NoteSpec(
                            message: "Use @JSClass on a struct wrapper to synthesize jsObject and JS bridging members.",
                            line: 1,
                            column: 1
                        )
                    ],
                    fixIts: [
                        FixItSpec(message: "Change 'class' to 'struct'")
                    ]
                )
            ],
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func _enum() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            enum MyEnum {
            }
            """,
            expandedSource: """
                enum MyEnum {
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "@JSClass can only be applied to structs.",
                    line: 1,
                    column: 1,
                    notes: [
                        NoteSpec(
                            message: "Use @JSClass on a struct wrapper to synthesize jsObject and JS bridging members.",
                            line: 1,
                            column: 1
                        )
                    ]
                )
            ],
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func _actor() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            actor MyActor {
            }
            """,
            expandedSource: """
                actor MyActor {
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message: "@JSClass can only be applied to structs.",
                    line: 1,
                    column: 1,
                    notes: [
                        NoteSpec(
                            message: "Use @JSClass on a struct wrapper to synthesize jsObject and JS bridging members.",
                            line: 1,
                            column: 1
                        )
                    ]
                )
            ],
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func structWithDifferentJSObjectName() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass {
                var otherProperty: String
            }
            """,
            expandedSource: """
                struct MyClass {
                    var otherProperty: String

                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func structWithDifferentInit() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass {
                init(name: String) {
                }
            }
            """,
            expandedSource: """
                struct MyClass {
                    init(name: String) {
                    }

                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func structWithMultipleMembers() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass {
                var name: String
                var age: Int
            }
            """,
            expandedSource: """
                struct MyClass {
                    var name: String
                    var age: Int

                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func structWithComment() {
        TestSupport.assertMacroExpansion(
            """
            /// Documentation comment
            @JSClass
            struct MyClass {
            }
            """,
            expandedSource: """
                /// Documentation comment
                struct MyClass {

                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func structAlreadyConforms() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
            }
            """,
            expandedSource: """
                struct MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {

                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func publicStructSynthesizesPublicMembers() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            public struct MyClass {
            }
            """,
            expandedSource: """
                public struct MyClass {

                    public let jsObject: JSObject

                    public init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func packageStructSynthesizesPackageMembers() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            package struct MyClass {
            }
            """,
            expandedSource: """
                package struct MyClass {

                    package let jsObject: JSObject

                    package init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension MyClass: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func privateStructIsRejected() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            private struct MyClass {
            }
            """,
            expandedSource: """
                private struct MyClass {
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@JSClass does not support private/fileprivate access level. Use internal, package, or public.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func nestedJSClassStruct() {
        let combinedSpecs: [String: MacroSpec] = [
            "JSClass": MacroSpec(
                type: JSClassMacro.self,
                conformances: ["_JSBridgedClass", "BridgedSwiftGenericBridgeable"]
            ),
            "JSGetter": MacroSpec(type: JSGetterMacro.self),
        ]
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct User {
                @JSGetter
                var stats: Stats

                @JSClass
                struct Stats {
                    @JSGetter
                    var health: Int
                }
            }
            """,
            expandedSource: """
                struct User {
                    var stats: Stats {
                        get throws(JSException) {
                            return try _$User_stats_get(self.jsObject)
                        }
                    }
                    struct Stats {
                        var health: Int {
                            get throws(JSException) {
                                return try _$Stats_health_get(self.jsObject)
                            }
                        }

                        let jsObject: JSObject

                        init(unsafelyWrapping jsObject: JSObject) {
                            self.jsObject = jsObject
                        }
                    }

                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }

                extension User.Stats: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }

                extension User: _JSBridgedClass, BridgedSwiftGenericBridgeable {
                }
                """,
            macroSpecs: combinedSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func fileprivateStructIsRejected() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            fileprivate struct MyClass {
            }
            """,
            expandedSource: """
                fileprivate struct MyClass {
                }
                """,
            diagnostics: [
                DiagnosticSpec(
                    message:
                        "@JSClass does not support private/fileprivate access level. Use internal, package, or public.",
                    line: 1,
                    column: 1
                )
            ],
            macroSpecs: macroSpecs,
            indentationWidth: indentationWidth
        )
    }

    @Test func noncopyableStruct() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            public struct MyClass: ~Copyable {
            }
            """,
            expandedSource: """
                public struct MyClass: ~Copyable {

                    public let jsRef: JSUniqueRef

                    public init(unsafelyWrapping jsRef: consuming JSUniqueRef) {
                        self.jsRef = jsRef
                    }

                    public consuming func takeJSRef() -> JSUniqueRef {
                        jsRef
                    }
                }

                extension MyClass: _JSUniqueBridgedClass {
                }
                """,
            macroSpecs: [
                "JSClass": MacroSpec(
                    type: JSClassMacro.self,
                    conformances: ["_JSBridgedClass", "_JSUniqueBridgedClass", "BridgedSwiftGenericBridgeable"]
                )
            ],
            indentationWidth: indentationWidth
        )
    }

    @Test func structAlreadyConformingThroughAnotherProtocol() {
        TestSupport.assertMacroExpansion(
            """
            @JSClass
            struct MyClass: JSBridgedClass {
            }
            """,
            expandedSource: """
                struct MyClass: JSBridgedClass {

                    let jsObject: JSObject

                    init(unsafelyWrapping jsObject: JSObject) {
                        self.jsObject = jsObject
                    }
                }
                """,
            macroSpecs: [
                // The compiler passes only the conformances the struct lacks.
                "JSClass": MacroSpec(type: JSClassMacro.self, conformances: ["_JSUniqueBridgedClass"])
            ],
            indentationWidth: indentationWidth
        )
    }
}
