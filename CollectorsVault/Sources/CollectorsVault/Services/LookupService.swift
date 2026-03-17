import Foundation

// MARK: - Lookup Result

/// Partial data returned from a barcode or title lookup.
/// The user can review and confirm before adding to the vault.
struct LookupResult: Identifiable {
    var id: UUID = UUID()
    var title: String
    var originalTitle: String?
    var year: Int?
    var editionTitle: String?
    var format: MediaFormat = .bluray
    var editionType: EditionType = .standard
    var studio: String?
    var labelName: String?
    var barcode: String?
    var remotePosterPath: String?
    var tmdbID: Int?
    var imdbID: String?
    var regionCode: RegionCode = .regionFree
    var hasIMAXScenes: Bool = false
    var hasDolbyVision: Bool = false
    var hasHDR10: Bool = false
    var hasDolbyAtmos: Bool = false
    var overview: String?

    /// Converts a lookup result into a draft MovieEdition for editing.
    func toDraftEdition(status: CollectionStatus = .owned) -> MovieEdition {
        MovieEdition(
            title: title,
            originalTitle: originalTitle,
            year: year,
            editionTitle: editionTitle,
            tmdbID: tmdbID,
            imdbID: imdbID,
            format: format,
            editionType: editionType,
            regionCode: regionCode,
            barcode: barcode,
            labelName: labelName,
            studio: studio,
            collectionStatus: status,
            remotePosterPath: remotePosterPath,
            hasIMAXScenes: hasIMAXScenes,
            hasDolbyVision: hasDolbyVision,
            hasHDR10: hasHDR10,
            hasDolbyAtmos: hasDolbyAtmos,
            collectorNotes: overview
        )
    }
}

// MARK: - LookupService

/// Handles barcode scanning results and title/TMDB search lookups.
///
/// Currently structured with a real TMDb search implementation and a
/// mock barcode lookup. Replace `lookupBarcode` with a real endpoint
/// (EAN/UPC database or Open Movie Database) when available.
actor LookupService {

    // MARK: - TMDb

    private var tmdbAPIKey: String {
        UserDefaults.standard.string(forKey: "tmdb_api_key") ?? ""
    }

    private let session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        return URLSession(configuration: config)
    }()

    private let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        return d
    }()

    // MARK: - Barcode Lookup

    /// Lookup a UPC/EAN barcode.
    /// Currently returns a mock result; replace with a real disc database
    /// (e.g. UPC Item DB, Open Movie Database) in production.
    func lookupBarcode(_ barcode: String) async throws -> LookupResult? {
        // Check cache
        if let cached = barcodeCache[barcode] { return cached }

        // TODO: Replace with real barcode lookup API call
        // Returning nil to signal "not found in database" —
        // the UI should then fall back to manual TMDb search.
        return nil
    }

    private var barcodeCache: [String: LookupResult] = [:]

    // MARK: - TMDb Search

    struct TMDbSearchResponse: Codable {
        var results: [TMDbMovie]
    }

    struct TMDbMovie: Codable {
        var id: Int
        var title: String
        var originalTitle: String?
        var releaseDate: String?
        var posterPath: String?
        var overview: String?
    }

    func searchTMDb(query: String) async throws -> [LookupResult] {
        guard !tmdbAPIKey.isEmpty else { return [] }

        var components = URLComponents(string: "https://api.themoviedb.org/3/search/movie")!
        components.queryItems = [
            .init(name: "api_key", value: tmdbAPIKey),
            .init(name: "query", value: query),
            .init(name: "language", value: "en-US"),
            .init(name: "page", value: "1")
        ]
        guard let url = components.url else { return [] }

        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return [] }

        let result = try decoder.decode(TMDbSearchResponse.self, from: data)
        return result.results.map { movie in
            let year = movie.releaseDate.flatMap { str -> Int? in
                guard str.count >= 4 else { return nil }
                return Int(str.prefix(4))
            }
            return LookupResult(
                title: movie.title,
                originalTitle: movie.originalTitle,
                year: year,
                remotePosterPath: movie.posterPath,
                tmdbID: movie.id,
                overview: movie.overview
            )
        }
    }

    // MARK: - TMDb Details

    struct TMDbMovieDetail: Codable {
        var id: Int
        var title: String
        var originalTitle: String?
        var releaseDate: String?
        var posterPath: String?
        var overview: String?
        var productionCompanies: [TMDbCompany]?
        var imdbId: String?
    }

    struct TMDbCompany: Codable {
        var name: String
    }

    func fetchTMDbDetails(tmdbID: Int) async throws -> LookupResult? {
        guard !tmdbAPIKey.isEmpty else { return nil }

        let urlString = "https://api.themoviedb.org/3/movie/\(tmdbID)?api_key=\(tmdbAPIKey)&language=en-US"
        guard let url = URL(string: urlString) else { return nil }

        let (data, response) = try await session.data(from: url)
        guard let http = response as? HTTPURLResponse, http.statusCode == 200 else { return nil }

        let movie = try decoder.decode(TMDbMovieDetail.self, from: data)
        let year = movie.releaseDate.flatMap { str -> Int? in
            guard str.count >= 4 else { return nil }
            return Int(str.prefix(4))
        }

        return LookupResult(
            title: movie.title,
            originalTitle: movie.originalTitle,
            year: year,
            studio: movie.productionCompanies?.first?.name,
            remotePosterPath: movie.posterPath,
            tmdbID: movie.id,
            imdbID: movie.imdbId,
            overview: movie.overview
        )
    }
}
