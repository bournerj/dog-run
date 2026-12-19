import SwiftUI

/// Three stars, some filled. Filled ones are gold; empty ones are an outline,
/// so the count never depends on colour.
public struct DSStars: View {
    public enum Size {
        case row
        case result
    }

    private let earned: Int
    private let size: Size
    @ScaledMetric(relativeTo: .body) private var rowSize = DSSize.star
    @ScaledMetric(relativeTo: .largeTitle) private var resultSize = DSSize.resultStar

    public init(earned: Int, size: Size = .row) {
        self.earned = earned
        self.size = size
    }

    public var body: some View {
        HStack(spacing: size == .row ? DSSpacing.xxs : DSSpacing.xs) {
            ForEach(1...3, id: \.self) { index in
                Image(systemName: (index <= earned ? DSIcon.star : DSIcon.starEmpty).rawValue)
                    .font(.system(size: size == .row ? rowSize : resultSize))
                    .foregroundStyle(index <= earned ? DSColor.boost : DSColor.textSecondary)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(DSStrings.starsEarned(earned)))
    }
}
