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

struct ShowTipOnceUseCase: ShowTipOnce {
    let repository: any TipsRepository

    func callAsFunction(_ tip: String) -> Bool {
        repository.showOnce(tip)
    }
}
