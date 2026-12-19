import Foundation

/// The courses' names, shared by every screen that mentions a course.
public enum DSCourseName {
    public static func name(for number: Int) -> LocalizedStringResource {
        switch number {
        case 1: DSStrings.courseName1
        case 2: DSStrings.courseName2
        case 3: DSStrings.courseName3
        case 4: DSStrings.courseName4
        default: DSStrings.courseName5
        }
    }
}
