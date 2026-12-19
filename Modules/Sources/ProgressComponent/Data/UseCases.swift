struct GetProgressUseCase: GetProgress {
    let repository: any ProgressRepository

    func callAsFunction() -> Progress {
        repository.progress()
    }
}

struct RecordRunResultUseCase: RecordRunResult {
    let repository: any ProgressRepository

    func callAsFunction(course: Int, time: Duration, stars: Int) -> RunRecord {
        repository.record(course: course, time: time, stars: stars)
    }
}
