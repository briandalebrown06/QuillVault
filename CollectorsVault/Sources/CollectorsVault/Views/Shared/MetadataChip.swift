import SwiftUI

// MARK: - MetadataChip

/// A compact pill badge for displaying format, edition type, spec, or status tags.
struct MetadataChip: View {
    let label: String
    var color: Color = Color(hex: "#90CAF9")
    var systemImage: String? = nil
    var style: ChipStyle = .filled

    enum ChipStyle { case filled, outline, ghost }

    var body: some View {
        HStack(spacing: 4) {
            if let icon = systemImage {
                Image(systemName: icon)
                    .font(.caption2.weight(.semibold))
            }
            Text(label)
                .font(.caption2.weight(.semibold))
                .lineLimit(1)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(background)
        .foregroundStyle(foreground)
        .clipShape(Capsule())
    }

    @ViewBuilder
    private var background: some View {
        switch style {
        case .filled:
            color.opacity(0.2)
        case .outline:
            Color.clear.overlay(
                Capsule().strokeBorder(color.opacity(0.5), lineWidth: 1)
            )
        case .ghost:
            Color.white.opacity(0.05)
        }
    }

    private var foreground: Color {
        switch style {
        case .filled: return color
        case .outline: return color
        case .ghost: return .secondary
        }
    }
}

// MARK: - FormatChip

struct FormatChip: View {
    let format: MediaFormat

    var body: some View {
        MetadataChip(
            label: format.displayName,
            color: Color(hex: format.badgeColor),
            systemImage: format.systemImage
        )
    }
}

// MARK: - SpecChip

struct SpecChip: View {
    let label: String

    var body: some View {
        MetadataChip(label: label, color: Color(hex: "#CE93D8"), style: .filled)
    }
}

// MARK: - BuyRecommendationBadge

struct BuyRecommendationBadge: View {
    let recommendation: BuyRecommendation

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: recommendation.systemImage)
                .font(.caption2.weight(.bold))
            Text(recommendation.rawValue)
                .font(.caption2.weight(.bold))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color(hex: recommendation.color).opacity(0.2))
        .foregroundStyle(Color(hex: recommendation.color))
        .clipShape(Capsule())
    }
}
