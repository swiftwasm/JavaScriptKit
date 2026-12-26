import XCTest
import JavaScriptKit

@JS enum KeywordMode {
    case `default`
    case `class`
    case plain
}

@JS enum KeywordTheme: String {
    case `default`
    case `return`
    case plain
}

@JS enum KeywordPayload {
    case `default`(Int)
    case `case`(String)
}

@JS enum EnumBacktickedCaseExports {
    @JS static func roundTripKeywordMode(_ value: KeywordMode = .`default`) -> KeywordMode { value }
    @JS static func roundTripKeywordTheme(_ value: KeywordTheme = .default) -> KeywordTheme { value }
    @JS static func roundTripKeywordPayload(_ value: KeywordPayload) -> KeywordPayload { value }
}

@JSClass struct EnumBacktickedCaseImports {
    @JSFunction static func jsRoundTripKeywordMode(_ value: KeywordMode) throws(JSException) -> KeywordMode
    @JSFunction static func jsRoundTripKeywordTheme(_ value: KeywordTheme) throws(JSException) -> KeywordTheme
    @JSFunction static func jsKeywordThemeRawValue(_ value: KeywordTheme) throws(JSException) -> String
    @JSFunction static func runJsEnumBacktickedCaseTests() throws(JSException)
}

final class EnumBacktickedCaseTests: XCTestCase {
    func testImportedBacktickedEnumCases() throws {
        XCTAssertEqual(try EnumBacktickedCaseImports.jsRoundTripKeywordMode(.default), .default)
        XCTAssertEqual(try EnumBacktickedCaseImports.jsRoundTripKeywordMode(.class), .class)
        XCTAssertEqual(try EnumBacktickedCaseImports.jsRoundTripKeywordTheme(.default), .default)
        XCTAssertEqual(try EnumBacktickedCaseImports.jsRoundTripKeywordTheme(.return), .return)
        XCTAssertEqual(try EnumBacktickedCaseImports.jsKeywordThemeRawValue(.default), "default")
    }

    func testExportedBacktickedEnumCases() throws {
        try EnumBacktickedCaseImports.runJsEnumBacktickedCaseTests()
    }
}
