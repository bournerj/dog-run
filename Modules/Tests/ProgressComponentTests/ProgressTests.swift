import CacheTest
import Testing
@testable import ProgressComponent

@Suite struct ProgressTests {
    private let assembler = ProgressComponentAssembler(cacheProvider: TestCacheProvider())

    @Test func startsEmpty() {
        #expect(assembler.getProgress().courses.isEmpty)
        #expect(assembler.getProgress().totalStars == 0)
    }

    @Test func firstFinishIsANewBestWithNothingToBeFasterThan() {
        let record = assembler.recordRunResult(course: 1, time: .seconds(45), stars: 2)

        #expect(record.isNewBest)
        #expect(record.previousBest == nil)
        #expect(record.improvement == nil)
        #expect(record.stars == 2)
    }

    @Test func fasterRunReplacesTheBestAndSaysByHowMuch() {
        _ = assembler.recordRunResult(course: 1, time: .seconds(45), stars: 2)
        let record = assembler.recordRunResult(course: 1, time: .milliseconds(43_400), stars: 2)

        #expect(record.isNewBest)
        #expect(record.improvement == .milliseconds(1_600))
        #expect(assembler.getProgress().courses[1]?.bestTime == .milliseconds(43_400))
    }

    @Test func slowerRunKeepsTheBest() {
        _ = assembler.recordRunResult(course: 1, time: .seconds(45), stars: 2)
        let record = assembler.recordRunResult(course: 1, time: .seconds(50), stars: 1)

        #expect(!record.isNewBest)
        #expect(record.improvement == nil)
        #expect(record.stars == 2)
        #expect(assembler.getProgress().courses[1]?.bestTime == .seconds(45))
        #expect(assembler.getProgress().courses[1]?.stars == 2)
    }

    @Test func starsAddUpAcrossCourses() {
        _ = assembler.recordRunResult(course: 1, time: .seconds(40), stars: 3)
        _ = assembler.recordRunResult(course: 2, time: .seconds(60), stars: 1)

        #expect(assembler.getProgress().totalStars == 4)
    }
}
