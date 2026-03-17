import SwiftUI

// MARK: - ItemDetailView

/// The collector dossier for a single edition.
/// Organized into collapsible sections for fast scanning.
struct ItemDetailView: View {
    let edition: MovieEdition
    @EnvironmentObject private var store: VaultStore
    @State private var showEditor = false
    @State private var showLoanSheet = false
    @State private var showWatchSheet = false
    @Environment(\.dismiss) private var dismiss

    private var liveEdition: MovieEdition {
        store.editions.first(where: { $0.id == edition.id }) ?? edition
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                // Header / hero
                DetailHeroSection(edition: liveEdition)

                // Quick action bar
                QuickActionBar(edition: liveEdition, showLoan: $showLoanSheet, showWatch: $showWatchSheet)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)

                // Content sections
                VStack(spacing: 16) {
                    CollectionMetadataSection(edition: liveEdition)

                    if liveEdition.hasPremiumSpecs || !liveEdition.specChips.isEmpty {
                        MediaSpecsSection(edition: liveEdition)
                    }

                    if liveEdition.collectionStatus == .wishlist {
                        WishlistIntelligenceSection(edition: liveEdition)
                    }

                    if !liveEdition.retailerLinks.isEmpty {
                        RetailerSection(edition: liveEdition)
                    }

                    FinancialSection(edition: liveEdition)

                    if liveEdition.isLoanedOut {
                        LoanStatusSection(edition: liveEdition)
                    }

                    WatchHistorySection(edition: liveEdition)

                    if let notes = liveEdition.collectorNotes, !notes.isEmpty {
                        NotesSection(notes: notes)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }
        }
        .navigationTitle(liveEdition.title)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black.ignoresSafeArea())
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Edit") { showEditor = true }
            }
        }
        .sheet(isPresented: $showEditor) {
            ItemEditorView(mode: .edit(liveEdition))
        }
        .sheet(isPresented: $showLoanSheet) {
            LoanEditorSheet(edition: liveEdition)
        }
        .sheet(isPresented: $showWatchSheet) {
            LogWatchSheet(edition: liveEdition)
        }
    }
}

// MARK: - Hero

private struct DetailHeroSection: View {
    let edition: MovieEdition

    var body: some View {
        ZStack(alignment: .bottom) {
            // Backdrop gradient
            LinearGradient(
                colors: [accentColor.opacity(0.4), .black],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 200)

            HStack(alignment: .bottom, spacing: 16) {
                CoverArtView(edition: edition)
                    .frame(width: 90, height: 132)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .shadow(color: .black.opacity(0.5), radius: 12)

                VStack(alignment: .leading, spacing: 6) {
                    Text(edition.title)
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    if let ed = edition.editionTitle {
                        Text(ed)
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 6) {
                        FormatChip(format: edition.format)
                        if edition.editionType != .standard {
                            MetadataChip(label: edition.editionType.rawValue, style: .outline)
                        }
                    }

                    if let year = edition.yearString {
                        Text(year)
                            .font(.caption)
                            .foregroundStyle(.tertiary)
                    }
                }
                Spacer()
            }
            .padding(16)
        }
    }

    private var accentColor: Color {
        edition.accentHex.map { Color(hex: $0) } ?? Color(hex: "#90CAF9")
    }
}

// MARK: - Quick Action Bar

private struct QuickActionBar: View {
    let edition: MovieEdition
    @Binding var showLoan: Bool
    @Binding var showWatch: Bool
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        HStack(spacing: 10) {
            ActionButton(
                icon: "eye.fill",
                label: "Watch",
                color: Color(hex: "#90CAF9")
            ) {
                showWatch = true
            }

            ActionButton(
                icon: edition.isFavorite ? "heart.fill" : "heart",
                label: "Favorite",
                color: Color(hex: "#F48FB1"),
                isActive: edition.isFavorite
            ) {
                var updated = edition
                updated.isFavorite.toggle()
                store.updateEdition(updated)
            }

            ActionButton(
                icon: "person.2.fill",
                label: "Loan",
                color: Color(hex: "#A5D6A7")
            ) {
                showLoan = true
            }

            ActionButton(
                icon: "arrow.up.circle.fill",
                label: "Upgrade",
                color: Color(hex: "#FFB74D"),
                isActive: edition.isUpgradeCandidate
            ) {
                var updated = edition
                updated.isUpgradeCandidate.toggle()
                store.updateEdition(updated)
            }
        }
    }
}

private struct ActionButton: View {
    let icon: String
    let label: String
    let color: Color
    var isActive: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(isActive ? color : .secondary)
                Text(label)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(isActive ? color.opacity(0.15) : Color.white.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }
}

// MARK: - Collection Metadata

private struct CollectionMetadataSection: View {
    let edition: MovieEdition

    var body: some View {
        DetailCard(title: "Collection", icon: "opticaldisc.fill") {
            VStack(spacing: 10) {
                DetailRow(label: "Status", value: edition.collectionStatus.rawValue)
                DetailRow(label: "Watch", value: edition.watchStatus.rawValue)
                DetailRow(label: "Packaging", value: edition.openWatchStatus.rawValue)
                DetailRow(label: "Condition", value: edition.condition.rawValue)
                if let loc = edition.storageLocationID {
                    DetailRow(label: "Location", value: loc.uuidString)
                }
                if edition.isBlindBuy {
                    DetailRow(label: "Blind Buy", value: "Yes")
                }
                if edition.isLimitedPressing {
                    DetailRow(label: "Limited Pressing", value: "Yes")
                }
                if let barcode = edition.barcode {
                    DetailRow(label: "Barcode", value: barcode)
                }
                if let region = edition.regionCode.rawValue as String? {
                    DetailRow(label: "Region", value: region)
                }
                if let label = edition.labelName {
                    DetailRow(label: "Label", value: label)
                }
                if let studio = edition.studio {
                    DetailRow(label: "Studio", value: studio)
                }
            }
        }
    }
}

// MARK: - Media Specs

private struct MediaSpecsSection: View {
    let edition: MovieEdition

    var body: some View {
        DetailCard(title: "A/V Specs", icon: "sparkles") {
            VStack(spacing: 10) {
                if !edition.specChips.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(edition.specChips, id: \.self) { SpecChip(label: $0) }
                        }
                    }
                }
                if let video = edition.videoNotes {
                    DetailRow(label: "Video", value: video)
                }
                if let audio = edition.audioNotes {
                    DetailRow(label: "Audio", value: audio)
                }
                if let cut = edition.cutName {
                    DetailRow(label: "Cut", value: cut)
                }
                if edition.hasCommentary, let commentary = edition.commentaryDetails {
                    DetailRow(label: "Commentary", value: commentary)
                }
                if let extras = edition.specialFeatures {
                    DetailRow(label: "Extras", value: extras)
                }
            }
        }
    }
}

// MARK: - Wishlist Intelligence

private struct WishlistIntelligenceSection: View {
    let edition: MovieEdition

    var body: some View {
        DetailCard(title: "Wishlist Intelligence", icon: "brain.fill") {
            VStack(spacing: 10) {
                HStack {
                    BuyRecommendationBadge(recommendation: edition.buyRecommendation)
                    Spacer()
                    Text(edition.recommendationReason)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.trailing)
                }

                if let target = edition.wishlistTargetPrice {
                    DetailRow(label: "Target", value: String(format: "$%.2f", target))
                }
                if let best = edition.bestCurrentPrice {
                    DetailRow(label: "Best Price", value: String(format: "$%.2f", best))
                }
                if let savings = edition.targetSavingsText {
                    DetailRow(label: "Gap", value: savings)
                }
                DetailRow(label: "Priority", value: edition.wishlistPriority.displayName)
                DetailRow(label: "Urgency", value: edition.purchaseUrgency.displayName)
                DetailRow(label: "OOP Risk", value: edition.oopRiskLevel.displayName)
                if let reason = edition.reasonWanted {
                    DetailRow(label: "Why Wanted", value: reason)
                }
            }
        }
    }
}

// MARK: - Retailer

private struct RetailerSection: View {
    let edition: MovieEdition

    var body: some View {
        DetailCard(title: "Retailers", icon: "cart.fill") {
            ForEach(edition.retailerLinks.sorted(by: { $0.price < $1.price })) { link in
                HStack {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(link.retailer)
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(.white)
                        if !link.isInStock {
                            Text("Out of Stock")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    Text(String(format: "$%.2f", link.price))
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(link == edition.bestRetailer ? Color(hex: "#A5D6A7") : .white)
                }
                .padding(.vertical, 6)
            }
        }
    }
}

// MARK: - Financial

private struct FinancialSection: View {
    let edition: MovieEdition

    var body: some View {
        DetailCard(title: "Financials", icon: "creditcard.fill") {
            VStack(spacing: 8) {
                if let paid = edition.lastPaidPrice {
                    DetailRow(label: "Paid", value: String(format: "$%.2f", paid))
                }
                if let value = edition.effectiveValue {
                    DetailRow(label: "Est. Value", value: String(format: "$%.2f", value))
                }
                if let market = edition.marketStats?.medianSold {
                    DetailRow(label: "Market Median", value: String(format: "$%.2f", market))
                }
            }
        }
    }
}

// MARK: - Loan Status

private struct LoanStatusSection: View {
    let edition: MovieEdition

    var body: some View {
        DetailCard(title: "On Loan", icon: "person.2.fill", accentColor: Color(hex: "#FFB74D")) {
            VStack(spacing: 8) {
                if let name = edition.loanedTo {
                    DetailRow(label: "Loaned To", value: name)
                }
                if let date = edition.loanedDate {
                    DetailRow(label: "Since", value: date.formatted(.dateTime.month(.abbreviated).day().year()))
                }
                if let due = edition.dueDate {
                    DetailRow(
                        label: "Due",
                        value: due.formatted(.dateTime.month(.abbreviated).day().year()),
                        accent: Date() > due ? Color(hex: "#EF5350") : .secondary
                    )
                }
            }
        }
    }
}

// MARK: - Watch History

private struct WatchHistorySection: View {
    let edition: MovieEdition
    @EnvironmentObject private var store: VaultStore

    private var watches: [WatchEvent] {
        store.watchEvents
            .filter { $0.editionID == edition.id || $0.filmKey == edition.filmKey }
            .sorted { $0.watchedOn > $1.watchedOn }
    }

    var body: some View {
        DetailCard(title: "Watch History", icon: "eye.fill") {
            if watches.isEmpty {
                Text("Not yet watched")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            } else {
                ForEach(watches) { event in
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(event.formattedDate)
                                .font(.subheadline)
                                .foregroundStyle(.white)
                            Text(event.sourceType.rawValue)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        if let stars = event.ratingStars {
                            Text(stars)
                                .font(.caption)
                                .foregroundStyle(Color(hex: "#FFD54F"))
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
    }
}

// MARK: - Notes

private struct NotesSection: View {
    let notes: String

    var body: some View {
        DetailCard(title: "Collector Notes", icon: "note.text") {
            Text(notes)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Detail Card

struct DetailCard<Content: View>: View {
    let title: String
    let icon: String
    var accentColor: Color = Color(hex: "#90CAF9")
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: title, icon: icon, accent: "#90CAF9")
            content
        }
        .padding(14)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }
}

// MARK: - Detail Row

struct DetailRow: View {
    let label: String
    let value: String
    var accent: Color = .secondary

    var body: some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.caption)
                .foregroundStyle(.tertiary)
                .frame(width: 100, alignment: .leading)
            Text(value)
                .font(.caption)
                .foregroundStyle(accent)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}

// MARK: - Stub Sheets (to be expanded)

struct LoanEditorSheet: View {
    let edition: MovieEdition
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: VaultStore
    @State private var friendName = ""
    @State private var dueDate = Date().addingTimeInterval(14 * 86400)
    @State private var hasDue = false

    var body: some View {
        NavigationStack {
            Form {
                TextField("Friend's name", text: $friendName)
                Toggle("Set due date", isOn: $hasDue)
                if hasDue {
                    DatePicker("Due", selection: $dueDate, displayedComponents: .date)
                }
            }
            .navigationTitle("Loan Disc")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Loan") {
                        store.loanEdition(editionID: edition.id, to: friendName, dueDate: hasDue ? dueDate : nil)
                        dismiss()
                    }
                    .disabled(friendName.isEmpty)
                }
            }
        }
    }
}

struct LogWatchSheet: View {
    let edition: MovieEdition
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: VaultStore
    @State private var source: WatchSourceType = .physicalDisc
    @State private var rating: Int = 0
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Picker("Source", selection: $source) {
                    ForEach(WatchSourceType.allCases) { s in Text(s.rawValue).tag(s) }
                }
                Picker("Rating", selection: $rating) {
                    Text("No rating").tag(0)
                    ForEach(1...5, id: \.self) { n in Text(String(repeating: "★", count: n)).tag(n) }
                }
                TextField("Notes", text: $notes, axis: .vertical)
            }
            .navigationTitle("Log Watch")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        store.logWatch(
                            editionID: edition.id,
                            filmKey: edition.filmKey,
                            source: source,
                            rating: rating > 0 ? rating : nil,
                            notes: notes.isEmpty ? nil : notes
                        )
                        dismiss()
                    }
                }
            }
        }
    }
}
