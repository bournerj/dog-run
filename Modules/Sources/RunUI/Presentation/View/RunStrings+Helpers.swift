import Foundation
import RunComponent

extension RunStrings {
    static func prompt(for kind: EncounterKind, isElevated: Bool = false) -> LocalizedStringResource {
        switch kind {
        case .snail: snailAhead
        case .turtle: turtleAhead
        case .sloth: slothAhead
        case .food: isElevated ? foodAirAhead : foodAhead
        case .treadmill: treadmillAhead
        case .cheetah: cheetahAhead
        }
    }

    static func outcome(_ result: EncounterResult) -> LocalizedStringResource {
        switch result {
        case .dodged: dodged
        case .hit: hit
        case .collected: collected
        }
    }

    static func waiting(_ move: Move?) -> LocalizedStringResource {
        move == .duck ? waitingDuck : waitingJump
    }
}
