import Foundation
import UniformTypeIdentifiers

// MARK: - Import Result

struct ImportResult {
    var addedCount: Int = 0
    var skippedCount: Int = 0
    var replacedCount: Int = 0
    var errors: [String] = []
}

// MARK: - ImportExportService

/// Handles JSON backup / restore and CSV import / export.
///
/// Intentionally separate from VaultStore to keep the store slim
/// and to allow import/export operations to run without live store mutation
/// until the user confirms.
actor ImportExportService {

    private let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        e.outputFormatting = [.prettyPrinted, .sortedKeys]
        return e
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    // MARK: - JSON Backup

    func exportJSONBackup(snapshot: VaultSnapshot) throws -> Data {
        try encoder.encode(snapshot)
    }

    func importJSONBackup(_ data: Data) throws -> VaultSnapshot {
        try decoder.decode(VaultSnapshot.self, from: data)
    }

    // MARK: - CSV Export

    func exportCSV(editions: [MovieEdition]) -> String {
        let header = [
            "Title", "Original Title", "Year", "Edition Title",
            "Format", "Edition Type", "Collection Status",
            "Watch Status", "Open/Watch Status", "Condition",
            "Label", "Studio", "Barcode", "Region",
            "Is Blind Buy", "Is Favorite", "Is Upgrade Candidate",
            "Has Dolby Vision", "Has HDR10", "Has HDR10+", "Has Atmos", "Has DTS:X", "Has IMAX",
            "Purchase Price", "Estimated Value",
            "Wishlist Target Price", "Wishlist Priority", "Purchase Urgency", "OOP Risk",
            "Tags", "Franchise", "Box Set",
            "Is Loaned Out", "Loaned To",
            "Acquired Date", "Collector Notes",
            "Times Watched", "Last Watched"
        ]

        let rows = editions.map { ed -> String in
            let fields: [String] = [
                csvField(ed.title),
                csvField(ed.originalTitle),
                csvField(ed.year.map(String.init)),
                csvField(ed.editionTitle),
                csvField(ed.format.rawValue),
                csvField(ed.editionType.rawValue),
                csvField(ed.collectionStatus.rawValue),
                csvField(ed.watchStatus.rawValue),
                csvField(ed.openWatchStatus.rawValue),
                csvField(ed.condition.rawValue),
                csvField(ed.labelName),
                csvField(ed.studio),
                csvField(ed.barcode),
                csvField(ed.regionCode.rawValue),
                csvField(ed.isBlindBuy ? "Yes" : "No"),
                csvField(ed.isFavorite ? "Yes" : "No"),
                csvField(ed.isUpgradeCandidate ? "Yes" : "No"),
                csvField(ed.hasDolbyVision ? "Yes" : "No"),
                csvField(ed.hasHDR10 ? "Yes" : "No"),
                csvField(ed.hasHDR10Plus ? "Yes" : "No"),
                csvField(ed.hasDolbyAtmos ? "Yes" : "No"),
                csvField(ed.hasDTSX ? "Yes" : "No"),
                csvField(ed.hasIMAXScenes ? "Yes" : "No"),
                csvField(ed.purchasePrice.map { String(format: "%.2f", $0) }),
                csvField(ed.estimatedValue.map { String(format: "%.2f", $0) }),
                csvField(ed.wishlistTargetPrice.map { String(format: "%.2f", $0) }),
                csvField(ed.wishlistPriority.displayName),
                csvField(ed.purchaseUrgency.displayName),
                csvField(ed.oopRiskLevel.displayName),
                csvField(ed.customTags.joined(separator: ";")),
                csvField(ed.franchiseName),
                csvField(ed.boxSetName),
                csvField(ed.isLoanedOut ? "Yes" : "No"),
                csvField(ed.loanedTo),
                csvField(ed.acquiredDate.map { $0.formatted(.dateTime.year().month().day()) }),
                csvField(ed.collectorNotes),
                csvField(String(ed.timesWatched)),
                csvField(ed.lastWatchedDate.map { $0.formatted(.dateTime.year().month().day()) })
            ]
            return fields.joined(separator: ",")
        }

        return ([header.map { csvField($0) }.joined(separator: ",")] + rows).joined(separator: "\n")
    }

    private func csvField(_ value: String?) -> String {
        guard let v = value, !v.isEmpty else { return "" }
        if v.contains(",") || v.contains("\"") || v.contains("\n") {
            return "\"\(v.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return v
    }

    // MARK: - CSV Import

    func importCSV(_ csvString: String, duplicateMode: ImportDuplicateMode, existing: [MovieEdition]) -> ([MovieEdition], ImportResult) {
        var result = ImportResult()
        var newEditions: [MovieEdition] = []
        let existingIDs = Set(existing.map { $0.filmKey })

        let lines = csvString.components(separatedBy: "\n").filter { !$0.isEmpty }
        guard lines.count > 1 else {
            result.errors.append("CSV appears empty or has no data rows.")
            return (newEditions, result)
        }

        let headers = parseCSVRow(lines[0])

        for line in lines.dropFirst() {
            let fields = parseCSVRow(line)
            guard fields.count >= 2 else { continue }

            func field(_ name: String) -> String? {
                guard let idx = headers.firstIndex(of: name), idx < fields.count else { return nil }
                let v = fields[idx].trimmingCharacters(in: .whitespaces)
                return v.isEmpty ? nil : v
            }

            guard let title = field("Title"), !title.isEmpty else { continue }

            var ed = MovieEdition(title: title)
            ed.originalTitle = field("Original Title")
            ed.year = field("Year").flatMap(Int.init)
            ed.editionTitle = field("Edition Title")
            ed.format = MediaFormat(rawValue: field("Format") ?? "") ?? .bluray
            ed.editionType = EditionType(rawValue: field("Edition Type") ?? "") ?? .standard
            ed.collectionStatus = CollectionStatus(rawValue: field("Collection Status") ?? "") ?? .owned
            ed.watchStatus = WatchStatus(rawValue: field("Watch Status") ?? "") ?? .unwatched
            ed.openWatchStatus = OpenWatchStatus(rawValue: field("Open/Watch Status") ?? "") ?? .openNotWatched
            ed.condition = ItemCondition(rawValue: field("Condition") ?? "") ?? .mint
            ed.labelName = field("Label")
            ed.studio = field("Studio")
            ed.barcode = field("Barcode")
            ed.regionCode = RegionCode(rawValue: field("Region") ?? "") ?? .regionFree
            ed.isBlindBuy = field("Is Blind Buy") == "Yes"
            ed.isFavorite = field("Is Favorite") == "Yes"
            ed.isUpgradeCandidate = field("Is Upgrade Candidate") == "Yes"
            ed.hasDolbyVision = field("Has Dolby Vision") == "Yes"
            ed.hasHDR10 = field("Has HDR10") == "Yes"
            ed.hasHDR10Plus = field("Has HDR10+") == "Yes"
            ed.hasDolbyAtmos = field("Has Atmos") == "Yes"
            ed.hasDTSX = field("Has DTS:X") == "Yes"
            ed.hasIMAXScenes = field("Has IMAX") == "Yes"
            ed.purchasePrice = field("Purchase Price").flatMap(Double.init)
            ed.estimatedValue = field("Estimated Value").flatMap(Double.init)
            ed.wishlistTargetPrice = field("Wishlist Target Price").flatMap(Double.init)
            ed.isLoanedOut = field("Is Loaned Out") == "Yes"
            ed.loanedTo = field("Loaned To")
            ed.collectorNotes = field("Collector Notes")
            ed.timesWatched = field("Times Watched").flatMap(Int.init) ?? 0

            if let tags = field("Tags") {
                ed.customTags = tags.components(separatedBy: ";").map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
            }
            ed.franchiseName = field("Franchise")
            ed.boxSetName = field("Box Set")

            // Duplicate handling
            if existingIDs.contains(ed.filmKey) {
                switch duplicateMode {
                case .skipDuplicates:
                    result.skippedCount += 1
                    continue
                case .addAnyway:
                    newEditions.append(ed)
                    result.addedCount += 1
                case .replaceMatches:
                    newEditions.append(ed)
                    result.replacedCount += 1
                }
            } else {
                newEditions.append(ed)
                result.addedCount += 1
            }
        }

        return (newEditions, result)
    }

    private func parseCSVRow(_ row: String) -> [String] {
        var fields: [String] = []
        var current = ""
        var inQuotes = false
        var chars = row.makeIterator()

        while let ch = chars.next() {
            if ch == "\"" {
                if inQuotes, let next = row.first(where: { _ in true }) {
                    // Check for escaped quote
                    inQuotes = false
                } else {
                    inQuotes = true
                }
            } else if ch == "," && !inQuotes {
                fields.append(current)
                current = ""
            } else {
                current.append(ch)
            }
        }
        fields.append(current)
        return fields
    }
}
