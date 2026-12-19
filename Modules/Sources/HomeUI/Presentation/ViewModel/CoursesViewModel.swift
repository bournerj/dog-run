import Observation
import ProgressComponent
import RunComponent

public struct CoursesState: Equatable {
    public struct Row: Equatable, Identifiable {
        public let level: Level
        public let progress: CourseProgress?
        public let isLocked: Bool
        public var id: Int { level.number }
    }

    public var rows: [Row] = []
    public var selected: Int?
    public var totalStars = 0

    public var selectedLevel: Level? {
        rows.first { $0.level.number == selected && !$0.isLocked }?.level
    }
}

public protocol CoursesViewModel: AnyObject, Observable {
    var state: CoursesState { get }
    /// Reads the courses and the player's progress. The screen calls this each time it appears.
    func load()
    func select(_ number: Int)
    /// Starts the chosen course.
    func start()
}
