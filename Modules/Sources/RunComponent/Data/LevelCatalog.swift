/// The courses. Lengths and times are proposals to tune by playing.
enum LevelCatalog {
    static let levels: [Level] = [
        make(1, length: 400, par: 48, gold: 40, unlock: 0, pattern: [.food, .snail, .turtle, .food, .snail, .treadmill, .turtle, .snail]),
        make(2, length: 560, par: 60, gold: 52, unlock: 0, pattern: [.snail, .food, .turtle, .treadmill, .snail, .sloth, .food, .turtle, .cheetah, .snail]),
        make(3, length: 720, par: 75, gold: 65, unlock: 0, pattern: [.turtle, .food, .snail, .sloth, .treadmill, .turtle, .cheetah, .snail, .food, .sloth, .turtle]),
        make(4, length: 880, par: 90, gold: 80, unlock: 6, pattern: [.snail, .turtle, .sloth, .food, .treadmill, .sloth, .snail, .cheetah, .turtle, .food, .sloth, .snail]),
        make(5, length: 1000, par: 105, gold: 92, unlock: 9, pattern: [.sloth, .turtle, .snail, .treadmill, .sloth, .food, .turtle, .cheetah, .sloth, .snail, .treadmill, .turtle, .sloth]),
    ]

    /// Spreads the pattern along the course, leaving room at the start for the
    /// launch and at the end before the finish line.
    private static func make(
        _ number: Int,
        length: Double,
        par: Int,
        gold: Int,
        unlock: Int,
        pattern: [EncounterKind]
    ) -> Level {
        let first = 60.0
        let last = length - 40
        let gap = (last - first) / Double(max(1, pattern.count - 1))
        let encounters = pattern.enumerated().map { index, kind in
            Encounter(kind: kind, position: first + gap * Double(index))
        }
        return Level(
            number: number,
            length: length,
            parTime: .seconds(par),
            goldTime: .seconds(gold),
            starsToUnlock: unlock,
            encounters: encounters
        )
    }
}
