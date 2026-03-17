import SwiftUI
import PhotosUI

// MARK: - ItemEditorView

/// Create or edit a MovieEdition.
/// Used for both new items (via + button or barcode scan) and editing existing ones.
struct ItemEditorView: View {

    enum Mode {
        case new
        case edit(MovieEdition)
    }

    let mode: Mode
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: VaultStore

    // Draft state
    @State private var draft: MovieEdition

    // Image picker
    @State private var photoItem: PhotosPickerItem?
    @State private var coverImage: UIImage?

    // Active section tracking
    @State private var activeSection: EditorSection = .identification

    enum EditorSection: String, CaseIterable, Identifiable {
        case identification = "Title & ID"
        case physical = "Format & Edition"
        case status = "Status"
        case specs = "A/V Specs"
        case wishlist = "Wishlist"
        case financial = "Financial"
        case storage = "Storage & Loan"
        case notes = "Notes & Tags"

        var id: String { rawValue }
        var systemImage: String {
            switch self {
            case .identification: return "textformat"
            case .physical: return "opticaldisc.fill"
            case .status: return "checkmark.circle.fill"
            case .specs: return "sparkles"
            case .wishlist: return "heart.fill"
            case .financial: return "creditcard.fill"
            case .storage: return "shippingbox.fill"
            case .notes: return "note.text"
            }
        }
    }

    init(mode: Mode) {
        self.mode = mode
        switch mode {
        case .new:
            _draft = State(initialValue: MovieEdition(title: ""))
        case .edit(let edition):
            _draft = State(initialValue: edition)
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Section picker
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(EditorSection.allCases) { section in
                            Button {
                                withAnimation { activeSection = section }
                            } label: {
                                HStack(spacing: 5) {
                                    Image(systemName: section.systemImage)
                                        .font(.caption)
                                    Text(section.rawValue)
                                        .font(.caption.weight(.medium))
                                }
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(activeSection == section ? Color(hex: "#90CAF9").opacity(0.2) : Color.white.opacity(0.05))
                                .foregroundStyle(activeSection == section ? Color(hex: "#90CAF9") : .secondary)
                                .clipShape(Capsule())
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                }

                // Section content
                Form {
                    switch activeSection {
                    case .identification: IdentificationSection(draft: $draft, coverImage: $coverImage, photoItem: $photoItem)
                    case .physical: PhysicalSection(draft: $draft)
                    case .status: StatusSection(draft: $draft)
                    case .specs: SpecsSection(draft: $draft)
                    case .wishlist: WishlistSection(draft: $draft)
                    case .financial: FinancialEditorSection(draft: $draft)
                    case .storage: StorageSection(draft: $draft)
                    case .notes: NotesTagsSection(draft: $draft)
                    }
                }
                .scrollContentBackground(.hidden)
                .background(Color.black)
            }
            .navigationTitle(mode.isNew ? "New Edition" : "Edit Edition")
            .navigationBarTitleDisplayMode(.inline)
            .background(Color.black.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { save() }
                        .disabled(draft.title.isEmpty)
                }
            }
            .onChange(of: photoItem) { _, newItem in
                Task {
                    if let data = try? await newItem?.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        coverImage = img
                    }
                }
            }
        }
    }

    private func save() {
        var final = draft
        final.dateModified = Date()

        // Save cover image if changed
        if let img = coverImage {
            if let filename = store.imageStore.saveImage(img, forEditionID: final.id) {
                final.localCoverImageFilename = filename
            }
        }

        switch mode {
        case .new:
            store.addEdition(final)
        case .edit:
            store.updateEdition(final)
        }
        dismiss()
    }
}

extension ItemEditorView.Mode {
    var isNew: Bool {
        if case .new = self { return true }
        return false
    }
}

// MARK: - Editor Sections

private struct IdentificationSection: View {
    @Binding var draft: MovieEdition
    @Binding var coverImage: UIImage?
    @Binding var photoItem: PhotosPickerItem?

    var body: some View {
        Section("Title & Identity") {
            TextField("Title", text: $draft.title)
            TextField("Original Title (optional)", text: bindOptional($draft.originalTitle))
            TextField("Edition Title (e.g. 4K Steelbook)", text: bindOptional($draft.editionTitle))
            HStack {
                Text("Year")
                Spacer()
                TextField("YYYY", value: $draft.year, format: .number)
                    .keyboardType(.numberPad)
                    .multilineTextAlignment(.trailing)
            }
            TextField("Barcode", text: bindOptional($draft.barcode))
                .keyboardType(.numberPad)
        }

        Section("Cover Art") {
            PhotosPicker(selection: $photoItem, matching: .images) {
                HStack {
                    if let img = coverImage {
                        Image(uiImage: img)
                            .resizable()
                            .scaledToFit()
                            .frame(height: 60)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                    } else {
                        Image(systemName: "photo.badge.plus")
                            .font(.title2)
                            .foregroundStyle(.secondary)
                    }
                    Text(coverImage == nil ? "Choose Cover Art" : "Change Cover Art")
                        .foregroundStyle(Color(hex: "#90CAF9"))
                }
            }
        }
    }
}

private struct PhysicalSection: View {
    @Binding var draft: MovieEdition

    var body: some View {
        Section("Format") {
            Picker("Format", selection: $draft.format) {
                ForEach(MediaFormat.allCases) { f in Text(f.displayName).tag(f) }
            }
            Picker("Edition Type", selection: $draft.editionType) {
                ForEach(EditionType.allCases) { e in Text(e.displayName).tag(e) }
            }
            Picker("Region", selection: $draft.regionCode) {
                ForEach(RegionCode.allCases) { r in Text(r.displayName).tag(r) }
            }
        }

        Section("Label & Studio") {
            TextField("Label", text: bindOptional($draft.labelName))
            TextField("Studio", text: bindOptional($draft.studio))
        }
    }
}

private struct StatusSection: View {
    @Binding var draft: MovieEdition

    var body: some View {
        Section("Collection") {
            Picker("Status", selection: $draft.collectionStatus) {
                ForEach(CollectionStatus.allCases) { s in Text(s.displayName).tag(s) }
            }
            Picker("Watch Status", selection: $draft.watchStatus) {
                ForEach(WatchStatus.allCases) { s in Text(s.displayName).tag(s) }
            }
            Picker("Packaging", selection: $draft.openWatchStatus) {
                ForEach(OpenWatchStatus.allCases) { s in Text(s.displayName).tag(s) }
            }
            Picker("Condition", selection: $draft.condition) {
                ForEach(ItemCondition.allCases) { c in Text(c.displayName).tag(c) }
            }
        }

        Section("Flags") {
            Toggle("Blind Buy", isOn: $draft.isBlindBuy)
            Toggle("Favorite", isOn: $draft.isFavorite)
            Toggle("Upgrade Candidate", isOn: $draft.isUpgradeCandidate)
            Toggle("Limited Pressing", isOn: $draft.isLimitedPressing)
            Toggle("Has Damage", isOn: $draft.hasDamage)
            if draft.hasDamage {
                TextField("Damage notes", text: bindOptional($draft.damageNotes))
            }
        }
    }
}

private struct SpecsSection: View {
    @Binding var draft: MovieEdition

    var body: some View {
        Section("Video") {
            Toggle("Dolby Vision", isOn: $draft.hasDolbyVision)
            Toggle("HDR10", isOn: $draft.hasHDR10)
            Toggle("HDR10+", isOn: $draft.hasHDR10Plus)
            Toggle("IMAX Scenes", isOn: $draft.hasIMAXScenes)
            Toggle("IMAX Enhanced", isOn: $draft.hasIMAXEnhanced)
            TextField("Video notes", text: bindOptional($draft.videoNotes))
        }

        Section("Audio") {
            Toggle("Dolby Atmos", isOn: $draft.hasDolbyAtmos)
            Toggle("Dolby Audio", isOn: $draft.hasDolbyAudio)
            Toggle("DTS:X", isOn: $draft.hasDTSX)
            TextField("Audio notes", text: bindOptional($draft.audioNotes))
        }

        Section("Cut & Extras") {
            TextField("Cut name (e.g. Director's Cut)", text: bindOptional($draft.cutName))
            Toggle("Has Commentary", isOn: $draft.hasCommentary)
            if draft.hasCommentary {
                TextField("Commentary details", text: bindOptional($draft.commentaryDetails))
            }
            TextField("Special features", text: bindOptional($draft.specialFeatures), axis: .vertical)
        }
    }
}

private struct WishlistSection: View {
    @Binding var draft: MovieEdition

    var body: some View {
        Section("Wishlist Strategy") {
            HStack {
                Text("Target Price")
                Spacer()
                TextField("$0.00", value: $draft.wishlistTargetPrice, format: .currency(code: "USD"))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            Picker("Priority", selection: $draft.wishlistPriority) {
                ForEach(WishlistPriority.allCases) { p in Text(p.displayName).tag(p) }
            }
            Picker("Urgency", selection: $draft.purchaseUrgency) {
                ForEach(PurchaseUrgency.allCases) { u in Text(u.displayName).tag(u) }
            }
            Picker("OOP Risk", selection: $draft.oopRiskLevel) {
                ForEach(OOPRiskLevel.allCases) { r in Text(r.displayName).tag(r) }
            }
            Toggle("Limited Pressing", isOn: $draft.isLimitedPressing)
            TextField("Why I want this", text: bindOptional($draft.reasonWanted), axis: .vertical)
        }
    }
}

private struct FinancialEditorSection: View {
    @Binding var draft: MovieEdition

    var body: some View {
        Section("Purchase") {
            HStack {
                Text("Purchase Price")
                Spacer()
                TextField("$0.00", value: $draft.purchasePrice, format: .currency(code: "USD"))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
            if let price = draft.purchasePrice {
                DatePicker("Acquired Date", selection: Binding(
                    get: { draft.acquiredDate ?? Date() },
                    set: { draft.acquiredDate = $0 }
                ), displayedComponents: .date)
            }
        }

        Section("Value") {
            HStack {
                Text("Estimated Value")
                Spacer()
                TextField("$0.00", value: $draft.estimatedValue, format: .currency(code: "USD"))
                    .keyboardType(.decimalPad)
                    .multilineTextAlignment(.trailing)
            }
        }
    }
}

private struct StorageSection: View {
    @Binding var draft: MovieEdition
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        Section("Storage Location") {
            Picker("Location", selection: $draft.storageLocationID) {
                Text("None").tag(Optional<UUID>.none)
                ForEach(store.storageLocations) { loc in
                    Text(loc.displayTitle).tag(Optional(loc.id))
                }
            }
        }

        Section("Box Set") {
            Toggle("This is a Box Set", isOn: $draft.isBoxSet)
            TextField("Box Set Name", text: bindOptional($draft.boxSetName))
            TextField("Franchise / Series", text: bindOptional($draft.franchiseName))
        }
    }
}

private struct NotesTagsSection: View {
    @Binding var draft: MovieEdition
    @State private var tagInput = ""

    var body: some View {
        Section("Notes") {
            TextField("Collector notes…", text: bindOptional($draft.collectorNotes), axis: .vertical)
                .lineLimit(5...15)
        }

        Section("Tags") {
            if !draft.customTags.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(draft.customTags, id: \.self) { tag in
                            HStack(spacing: 4) {
                                Text(tag)
                                    .font(.caption)
                                Button {
                                    draft.customTags.removeAll { $0 == tag }
                                } label: {
                                    Image(systemName: "xmark")
                                        .font(.caption2)
                                }
                            }
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.white.opacity(0.08))
                            .clipShape(Capsule())
                            .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            HStack {
                TextField("Add tag…", text: $tagInput)
                Button("Add") {
                    let tag = tagInput.trimmingCharacters(in: .whitespaces)
                    if !tag.isEmpty && !draft.customTags.contains(tag) {
                        draft.customTags.append(tag)
                    }
                    tagInput = ""
                }
                .disabled(tagInput.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
    }
}

// MARK: - Binding Helpers

private func bindOptional(_ binding: Binding<String?>) -> Binding<String> {
    Binding(
        get: { binding.wrappedValue ?? "" },
        set: { binding.wrappedValue = $0.isEmpty ? nil : $0 }
    )
}
