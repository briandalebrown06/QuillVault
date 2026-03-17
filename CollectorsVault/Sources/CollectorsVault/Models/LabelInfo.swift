import Foundation

/// Normalized boutique label metadata.
/// Used to move away from free-text label strings and enable
/// consistent filtering, grouping, and analytics.
struct LabelInfo: Codable, Identifiable, Hashable {
    var id: UUID = UUID()
    var fullName: String
    var shortCode: String
    var logoAssetName: String?
    var primaryColor: String?
    var isActive: Bool = true
    var website: String?
    var notes: String?

    // MARK: - Built-in Labels

    static let knownLabels: [LabelInfo] = [
        LabelInfo(fullName: "Criterion Collection", shortCode: "CRIT", logoAssetName: "label_criterion", primaryColor: "#000000"),
        LabelInfo(fullName: "Arrow Video", shortCode: "ARROW", logoAssetName: "label_arrow", primaryColor: "#E53935"),
        LabelInfo(fullName: "Synapse Films", shortCode: "SYNAPSE", logoAssetName: "label_synapse", primaryColor: "#1565C0"),
        LabelInfo(fullName: "Shout! Factory", shortCode: "SHOUT", logoAssetName: "label_shout", primaryColor: "#F57F17"),
        LabelInfo(fullName: "Scream Factory", shortCode: "SCREAM", logoAssetName: "label_scream", primaryColor: "#B71C1C"),
        LabelInfo(fullName: "Vinegar Syndrome", shortCode: "VS", logoAssetName: "label_vs", primaryColor: "#6A1B9A"),
        LabelInfo(fullName: "Kino Lorber", shortCode: "KINO", logoAssetName: "label_kino", primaryColor: "#004D40"),
        LabelInfo(fullName: "Imprint Films", shortCode: "IMPRINT", logoAssetName: "label_imprint", primaryColor: "#37474F"),
        LabelInfo(fullName: "Severin Films", shortCode: "SEVERIN", logoAssetName: "label_severin", primaryColor: "#1B5E20"),
        LabelInfo(fullName: "Second Sight Films", shortCode: "2SIGHT", logoAssetName: "label_secondsight", primaryColor: "#1A237E"),
        LabelInfo(fullName: "88 Films", shortCode: "88FILMS", logoAssetName: "label_88films", primaryColor: "#880E4F"),
        LabelInfo(fullName: "Eureka Entertainment", shortCode: "EUREKA", logoAssetName: "label_eureka", primaryColor: "#4A148C"),
        LabelInfo(fullName: "Powerhouse Films", shortCode: "POWER", logoAssetName: "label_powerhouse", primaryColor: "#BF360C"),
        LabelInfo(fullName: "Warner Bros.", shortCode: "WB", logoAssetName: "label_wb", primaryColor: "#1565C0"),
        LabelInfo(fullName: "Universal Pictures", shortCode: "UNI", logoAssetName: "label_universal", primaryColor: "#283593"),
        LabelInfo(fullName: "Sony Pictures", shortCode: "SONY", logoAssetName: "label_sony", primaryColor: "#263238"),
        LabelInfo(fullName: "Paramount Pictures", shortCode: "PARAM", logoAssetName: "label_paramount", primaryColor: "#004D40"),
        LabelInfo(fullName: "Disney / Disney+", shortCode: "DISNEY", logoAssetName: "label_disney", primaryColor: "#1565C0"),
        LabelInfo(fullName: "A24", shortCode: "A24", logoAssetName: "label_a24", primaryColor: "#212121"),
        LabelInfo(fullName: "Lionsgate", shortCode: "LIONS", logoAssetName: "label_lionsgate", primaryColor: "#C62828"),
        LabelInfo(fullName: "StudioCanal", shortCode: "STUDIO", logoAssetName: "label_studiocanal", primaryColor: "#1A237E"),
        LabelInfo(fullName: "Mill Creek Entertainment", shortCode: "MILL", logoAssetName: "label_millcreek", primaryColor: "#33691E"),
    ]

    static func find(shortCode: String) -> LabelInfo? {
        knownLabels.first { $0.shortCode.uppercased() == shortCode.uppercased() }
    }

    static func find(fullName: String) -> LabelInfo? {
        knownLabels.first { $0.fullName.lowercased() == fullName.lowercased() }
    }
}
