/// What the 3D world should show right now, as plain numbers. The screens fill
/// this in from the run; DesignSystem draws it.
public struct DSRunSceneModel: Equatable, Sendable {
    public enum ObstacleKind: Sendable, Equatable {
        case snail, turtle, sloth, food, treadmill, cheetah
    }

    public struct Obstacle: Equatable, Sendable {
        public let kind: ObstacleKind
        /// Metres from the start of the course.
        public let position: Double
        /// Settled: eaten, hopped or passed. Eaten food and a cheetah that was
        /// boarded disappear.
        public var isGone: Bool
        /// Floats in the air, for food the dog has to jump to reach.
        public let isElevated: Bool

        public init(kind: ObstacleKind, position: Double, isGone: Bool = false, isElevated: Bool = false) {
            self.kind = kind
            self.position = position
            self.isGone = isGone
            self.isElevated = isElevated
        }
    }

    /// How far along the course the dog is, in metres.
    public var distance: Double
    /// Grows while the dog's legs move; drives the running animation.
    public var stride: Double
    /// 0 for standing still, 1 for normal pace, 2 for flat out.
    public var pace: Double
    public var obstacles: [Obstacle]
    /// Where the finish line is, in metres from the start, if it is in view.
    public var finishPosition: Double?
    /// How high the dog is, 0 on the ground to 1 at the top of a jump.
    public var height: Double
    /// The dog is crouching.
    public var isDucking: Bool
    public var isRidingCheetah: Bool
    /// The start treadmill under the dog.
    public var showsStartTreadmill: Bool
    /// Where the camera is, in radians round the dog: 0 is straight behind
    /// (the chase view of a run), about 1.1 is the three-quarter view of Home.
    public var cameraAngle: Double
    /// How close the camera is to the dog on Home and Results: 1 is normal, 2 is twice as near.
    public var zoom: Double

    public init(
        distance: Double = 0,
        stride: Double = 0,
        pace: Double = 0,
        obstacles: [Obstacle] = [],
        finishPosition: Double? = nil,
        height: Double = 0,
        isDucking: Bool = false,
        isRidingCheetah: Bool = false,
        showsStartTreadmill: Bool = true,
        cameraAngle: Double = 0,
        zoom: Double = 1
    ) {
        self.distance = distance
        self.stride = stride
        self.pace = pace
        self.obstacles = obstacles
        self.finishPosition = finishPosition
        self.height = height
        self.isDucking = isDucking
        self.isRidingCheetah = isRidingCheetah
        self.showsStartTreadmill = showsStartTreadmill
        self.cameraAngle = cameraAngle
        self.zoom = zoom
    }

    /// Biscuit waiting on the start treadmill, as on Home.
    public static let idle = DSRunSceneModel(cameraAngle: 1.1)

    /// Biscuit by the finish line, as on Results.
    public static let finished = DSRunSceneModel(
        distance: 0, pace: 0, finishPosition: 7, showsStartTreadmill: false, cameraAngle: 0.5
    )
}
