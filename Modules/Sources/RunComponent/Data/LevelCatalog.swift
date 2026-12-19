/// The courses. Lengths and times are proposals to tune by playing.
enum LevelCatalog {
    static let levels: [Level] = [
        make(1, length: 1200, par: 46, gold: 40, unlock: 0, pattern: [.food, .snail, .turtle, .food, .snail, .treadmill, .turtle, .snail]),
        make(2, length: 1680, par: 64, gold: 56, unlock: 0, pattern: [.snail, .food, .turtle, .treadmill, .snail, .sloth, .food, .turtle, .cheetah, .snail]),
        make(3, length: 2160, par: 83, gold: 72, unlock: 0, pattern: [.turtle, .food, .snail, .sloth, .treadmill, .turtle, .cheetah, .snail, .food, .sloth, .turtle]),
        make(4, length: 2640, par: 101, gold: 88, unlock: 6, pattern: [.snail, .turtle, .sloth, .food, .treadmill, .sloth, .snail, .cheetah, .turtle, .food, .sloth, .snail]),
        make(5, length: 3000, par: 115, gold: 100, unlock: 9, pattern: [.sloth, .turtle, .snail, .treadmill, .sloth, .food, .turtle, .cheetah, .sloth, .snail, .treadmill, .turtle, .sloth]),
    ]

    /// Metres between things, about three seconds at normal speed.
    private static let spacing = 80.0

    /// Lays the pattern along the course again and again, leaving room at the
    /// start for the launch and at the end before the finish line. Every other
    /// food floats in the air.
    private static func make(
        _ number: Int,
        length: Double,
        par: Int,
        gold: Int,
        unlock: Int,
        pattern: [EncounterKind]
    ) -> Level {
        let first = 130.0
        let last = length - 90
        let count = Int((last - first) / spacing) + 1
        var foods = 0
        let encounters = (0..<count).map { index -> Encounter in
            let kind = pattern[index % pattern.count]
            var isElevated = false
            if kind == .food {
                isElevated = foods % 2 == 1
                foods += 1
            }
            return Encounter(kind: kind, position: first + spacing * Double(index), isElevated: isElevated)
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
