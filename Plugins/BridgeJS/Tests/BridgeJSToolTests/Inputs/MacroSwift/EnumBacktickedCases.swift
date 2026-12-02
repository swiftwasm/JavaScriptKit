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

@JS func roundTripKeywordMode(_ value: KeywordMode = .`default`) -> KeywordMode
@JS func roundTripKeywordTheme(_ value: KeywordTheme = .default) -> KeywordTheme
@JS func roundTripKeywordPayload(_ value: KeywordPayload) -> KeywordPayload

@JSFunction func jsRoundTripKeywordMode(_ value: KeywordMode) throws(JSException) -> KeywordMode
@JSFunction func jsRoundTripKeywordTheme(_ value: KeywordTheme) throws(JSException) -> KeywordTheme
