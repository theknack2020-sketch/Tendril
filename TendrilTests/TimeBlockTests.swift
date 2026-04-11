import Foundation
@testable import Tendril
import Testing

/// Unit tests for the ``TimeBlock`` enum. Focus on the raw-value roundtrip
/// and the `.anytime` always-current invariant. Hour-dependent tests of
/// `.current` / `isCurrentBlock` are intentionally limited because the
/// implementation reads `Date()` directly — refactoring to inject a clock is
/// out of scope for v2.0.0.
struct TimeBlockTests {
    @Test("Raw value constructs every case")
    func rawValueRoundtrip() {
        #expect(TimeBlock(rawValue: "anytime") == .anytime)
        #expect(TimeBlock(rawValue: "morning") == .morning)
        #expect(TimeBlock(rawValue: "afternoon") == .afternoon)
        #expect(TimeBlock(rawValue: "evening") == .evening)
    }

    @Test("Invalid raw value returns nil")
    func invalidRawValueReturnsNil() {
        #expect(TimeBlock(rawValue: "midnight") == nil)
    }

    @Test("allCases contains all four blocks in definition order")
    func allCasesCoversEveryBlock() {
        #expect(TimeBlock.allCases == [.anytime, .morning, .afternoon, .evening])
    }

    @Test("anytime.isCurrentBlock is always true")
    func anytimeAlwaysCurrent() {
        #expect(TimeBlock.anytime.isCurrentBlock)
    }

    @Test("Exactly one time-bound block is current at any moment")
    func exactlyOneBoundBlockIsCurrent() {
        let boundBlocks: [TimeBlock] = [.morning, .afternoon, .evening]
        let activeCount = boundBlocks.filter(\.isCurrentBlock).count
        #expect(activeCount == 1)
    }

    @Test("TimeBlock.current matches the currently active bound block")
    func currentMatchesActiveBoundBlock() {
        let current = TimeBlock.current
        #expect([.morning, .afternoon, .evening].contains(current))
        #expect(current.isCurrentBlock)
    }

    @Test("Short labels are stable for downstream accessibility text")
    func shortLabelsAreStable() {
        #expect(TimeBlock.anytime.shortLabel == "Any")
        #expect(TimeBlock.morning.shortLabel == "AM")
        #expect(TimeBlock.afternoon.shortLabel == "PM")
        #expect(TimeBlock.evening.shortLabel == "Eve")
    }
}
