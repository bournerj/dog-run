import Foundation
import RunComponent

extension RunStrings {
    static func prompt(for kind: EncounterKind) -> LocalizedStringResource {
        switch kind {
        case .snail: snailAhead
        case .turtle: turtleAhead
        case .sloth: slothAhead
        case .food: foodAhead
        case .treadmill: treadmillAhead
        case .cheetah: cheetahAhead
        }
    }

    static func outcome(_ grade: TapGrade) -> LocalizedStringResource {
        switch grade {
        case .perfect: perfect
        case .good: good
        case .miss: miss
        }
    }
}
