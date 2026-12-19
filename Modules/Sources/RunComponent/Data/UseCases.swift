struct GetLevelsUseCase: GetLevels {
    func callAsFunction() -> [Level] { LevelCatalog.levels }
}

struct StartRunUseCase: StartRun {
    func callAsFunction(level: Level, assist: TimingAssist) -> RunState {
        RunEngine.start(level: level, assist: assist)
    }
}

struct AdvanceRunUseCase: AdvanceRun {
    func callAsFunction(_ state: RunState, by seconds: Double) -> RunState {
        RunEngine.advance(state, by: seconds)
    }
}

struct TapInRunUseCase: TapInRun {
    func callAsFunction(_ state: RunState) -> RunState {
        RunEngine.tap(state)
    }
}

struct DuckInRunUseCase: DuckInRun {
    func callAsFunction(_ state: RunState, isDucking: Bool) -> RunState {
        RunEngine.setDucking(state, isDucking)
    }
}
