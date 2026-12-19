import Cache

struct RealProgressRepository: ProgressRepository {
    private let store: any CachedObject<ProgressDTO>

    init(cacheProvider: any CacheProvider) {
        store = cacheProvider.makeCachedObject(fileName: "progress", defaultValue: ProgressDTO())
    }

    func progress() -> Progress {
        Progress(courses: store.get().courses.mapValues {
            CourseProgress(bestTime: .milliseconds($0.bestMilliseconds), stars: $0.stars)
        })
    }

    func record(course: Int, time: Duration, stars: Int) -> RunRecord {
        let milliseconds = Int((time / .milliseconds(1)).rounded())
        var record = RunRecord(previousBest: nil, isNewBest: true, improvement: nil, stars: stars)
        store.update { dto in
            let existing = dto.courses[course]
            let previous = existing.map { Duration.milliseconds($0.bestMilliseconds) }
            let isBest = existing.map { milliseconds < $0.bestMilliseconds } ?? true
            let keptStars = max(stars, existing?.stars ?? 0)
            dto.courses[course] = .init(
                bestMilliseconds: isBest ? milliseconds : existing?.bestMilliseconds ?? milliseconds,
                stars: keptStars
            )
            record = RunRecord(
                previousBest: previous,
                isNewBest: isBest,
                // A first finish has nothing to be faster than.
                improvement: isBest ? previous.map { $0 - .milliseconds(milliseconds) } : nil,
                stars: keptStars
            )
        }
        return record
    }
}
