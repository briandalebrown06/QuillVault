import SwiftUI

// MARK: - CollectorCard

/// A standard edition card used in list and grid layouts throughout the app.
struct CollectorCard: View {
    let edition: MovieEdition
    var showStatus: Bool = true

    @EnvironmentObject private var store: VaultStore

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            // Cover
            CoverArtView(edition: edition)
                .frame(width: 60, height: 88)
                .clipShape(RoundedRectangle(cornerRadius: 6))

            // Metadata
            VStack(alignment: .leading, spacing: 6) {
                // Title + year
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(edition.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)

                    if let yr = edition.yearString {
                        Text(yr)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }

                // Edition title
                if let ed = edition.editionTitle {
                    Text(ed)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                }

                // Format + edition type chips
                HStack(spacing: 4) {
                    FormatChip(format: edition.format)
                    if edition.editionType != .standard {
                        MetadataChip(label: edition.editionType.rawValue, style: .outline)
                    }
                }

                // Spec chips
                if !edition.specChips.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 4) {
                            ForEach(edition.specChips, id: \.self) { chip in
                                SpecChip(label: chip)
                            }
                        }
                    }
                }

                // Bottom row: status / price / label
                HStack {
                    if let label = edition.labelName {
                        Text(label)
                            .font(.caption2)
                            .foregroundStyle(.tertiary)
                    }

                    Spacer()

                    if edition.collectionStatus == .wishlist {
                        if let price = edition.bestCurrentPrice {
                            Text(String(format: "$%.2f", price))
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(edition.underTargetPrice ? Color(hex: "#A5D6A7") : .secondary)
                        }
                        BuyRecommendationBadge(recommendation: edition.buyRecommendation)
                    } else if let value = edition.effectiveValue {
                        Text(String(format: "$%.0f", value))
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(accentColor.opacity(0.15), lineWidth: 1)
        )
    }

    private var accentColor: Color {
        edition.accentHex.map { Color(hex: $0) } ?? Color(hex: "#90CAF9")
    }
}

// MARK: - CoverArtView

struct CoverArtView: View {
    let edition: MovieEdition
    @EnvironmentObject private var store: VaultStore
    @State private var image: UIImage?

    var body: some View {
        ZStack {
            if let img = image {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(accentColor.opacity(0.15))
                Image(systemName: edition.coverSystemImage)
                    .font(.title2)
                    .foregroundStyle(accentColor.opacity(0.6))
            }
        }
        .task {
            if let filename = edition.localCoverImageFilename {
                image = store.imageStore.loadImage(filename: filename)
            }
        }
    }

    private var accentColor: Color {
        edition.accentHex.map { Color(hex: $0) } ?? Color(hex: "#90CAF9")
    }
}
