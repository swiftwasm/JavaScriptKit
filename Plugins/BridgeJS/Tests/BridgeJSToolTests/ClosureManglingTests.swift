import Testing

@testable import BridgeJSSkeleton

@Suite struct ClosureManglingTests {
    private func sig(async a: Bool, throws t: Bool) -> ClosureSignature {
        ClosureSignature(
            parameters: [.integer(.int)],
            consumingParameterIndices: [],
            returnType: .integer(.int),
            moduleName: "M",
            isAsync: a,
            isThrows: t
        )
    }

    @Test func effectsDisambiguateMangle() {
        let plain = sig(async: false, throws: false).mangleName
        let thr = sig(async: false, throws: true).mangleName
        let asy = sig(async: true, throws: false).mangleName
        let both = sig(async: true, throws: true).mangleName
        #expect(Set([plain, thr, asy, both]).count == 4)
        #expect(thr.contains("K"))
        #expect(asy.contains("Ya"))
        if let ya = both.range(of: "Ya"), let k = both.range(of: "K") {
            #expect(ya.lowerBound < k.lowerBound)
        } else {
            Issue.record("expected both Ya and K in async-throws mangle")
        }
    }

    @Test func ownershipDisambiguatesMangle() {
        func mangle(consuming indices: [Int]) -> String {
            ClosureSignature(
                parameters: [.jsUniqueRef(nil), .jsUniqueRef(nil)],
                consumingParameterIndices: indices,
                returnType: .void,
                moduleName: "M"
            ).mangleName
        }
        #expect(Set([mangle(consuming: []), mangle(consuming: [0]), mangle(consuming: [1])]).count == 3)
    }
}
