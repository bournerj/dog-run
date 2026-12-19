import DesignSystem
import Observation
import RunComponent

/// What the Run screen shows. Plain values, so tests can compare them.
public struct RunScreenState: Equatable {
    public enum Prompt: Equatable {
        case ahead(EncounterKind, isElevated: Bool)
        case riding(secondsLeft: Int)
        case waiting(Move?)
    }

    public struct Outcome: Equatable {
        public let sequence: Int
        public let result: EncounterResult
    }

    public var run: RunState
    public var isPaused = false
    /// The first-run "How to play" card is up; the run waits until it is closed.
    public var showsTutorial = false
    public var scene = DSRunSceneModel.idle
    public var prompt: Prompt?
    /// The latest tap result, for a moment after it happens.
    public var outcome: Outcome?
    /// Number and name of the course, for the pause card.
    public var courseNumber: Int { run.level.number }
}

public protocol RunViewModel: AnyObject, Observable {
    var state: RunScreenState { get }
    /// The player's tap: a jump (and the launch on GO). For VoiceOver and Switch Control.
    func tap()
    /// A finger went down on the screen. A quick touch jumps; holding ducks.
    func touchDown()
    /// The finger came up.
    func touchUp()
    /// Closes the first-run card and lets the run start.
    func dismissTutorial()
    func pause()
    func resume()
    func restart()
    func quit()
    /// Moves the run on by `seconds` of real time. The screen calls this every frame.
    func advance(by seconds: Double)
}
