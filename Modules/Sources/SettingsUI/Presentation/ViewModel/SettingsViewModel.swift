import Observation
import SettingsComponent

public protocol SettingsViewModel: AnyObject, Observable {
    var settings: Settings { get }
    /// Reads what is saved. The screen calls this each time it appears.
    func load()
    /// Changes one or more settings and saves them.
    func change(_ change: (inout Settings) -> Void)
}
