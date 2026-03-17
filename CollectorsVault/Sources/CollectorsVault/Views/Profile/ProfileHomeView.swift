import SwiftUI
import UniformTypeIdentifiers

// MARK: - ProfileHomeView

/// Control room / admin area. Settings, backup, export, and utilities.
struct ProfileHomeView: View {
    @EnvironmentObject private var store: VaultStore
    @State private var showExportSheet = false
    @State private var showImportSheet = false
    @State private var showResetConfirmation = false
    @State private var exportData: Data?
    @State private var tmdbKey = UserDefaults.standard.string(forKey: "tmdb_api_key") ?? ""

    var body: some View {
        NavigationStack {
            List {
                // Stats summary
                Section {
                    ProfileStatsSummary()
                }

                // TMDb token
                Section("TMDb API Key") {
                    TextField("Token for movie lookup", text: $tmdbKey)
                        .font(.system(.body, design: .monospaced))
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                        .onChange(of: tmdbKey) { _, new in
                            UserDefaults.standard.set(new, forKey: "tmdb_api_key")
                        }
                }

                // Backup & Export
                Section("Backup & Export") {
                    Button {
                        Task { await exportBackup() }
                    } label: {
                        Label("Export Full Backup (JSON)", systemImage: "square.and.arrow.up.fill")
                    }

                    Button {
                        exportCSV()
                    } label: {
                        Label("Export Collection CSV", systemImage: "tablecells")
                    }
                }

                // Import
                Section("Import") {
                    Button {
                        showImportSheet = true
                    } label: {
                        Label("Import Backup or CSV", systemImage: "square.and.arrow.down.fill")
                    }
                }

                // Locations shortcut
                Section("Organization") {
                    NavigationLink(destination: LocationsHomeView()) {
                        Label("Storage Locations", systemImage: "shippingbox.fill")
                    }
                    NavigationLink(destination: LoansHomeView()) {
                        Label("Loans", systemImage: "person.2.fill")
                    }
                    NavigationLink(destination: SmartCollectionsHomeView()) {
                        Label("Smart Collections", systemImage: "sparkles")
                    }
                }

                // Danger zone
                Section {
                    Button(role: .destructive) {
                        showResetConfirmation = true
                    } label: {
                        Label("Reset to Sample Data", systemImage: "arrow.counterclockwise")
                    }
                } header: {
                    Text("Danger Zone")
                        .foregroundStyle(.red)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black)
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
            .confirmationDialog(
                "Reset to sample data?",
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Reset", role: .destructive) { store.resetToSampleData() }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This will replace all current data with sample content.")
            }
            .sheet(isPresented: $showExportSheet) {
                if let data = exportData {
                    ShareSheet(items: [data])
                }
            }
            .fileImporter(
                isPresented: $showImportSheet,
                allowedContentTypes: [.json, .commaSeparatedText],
                allowsMultipleSelection: false
            ) { result in
                Task { await handleImport(result) }
            }
        }
    }

    // MARK: - Export

    private func exportBackup() async {
        let service = ImportExportService()
        let snapshot = VaultSnapshot(
            editions: store.editions,
            orders: store.orders,
            watchEvents: store.watchEvents,
            transactions: store.transactions,
            storageLocations: store.storageLocations,
            loanRecords: store.loanRecords
        )
        if let data = try? await service.exportJSONBackup(snapshot: snapshot) {
            exportData = data
            showExportSheet = true
        }
    }

    private func exportCSV() {
        Task {
            let service = ImportExportService()
            let csv = await service.exportCSV(editions: store.editions)
            guard let data = csv.data(using: .utf8) else { return }
            exportData = data
            showExportSheet = true
        }
    }

    // MARK: - Import

    private func handleImport(_ result: Result<[URL], Error>) async {
        guard case .success(let urls) = result, let url = urls.first else { return }
        guard url.startAccessingSecurityScopedResource() else { return }
        defer { url.stopAccessingSecurityScopedResource() }

        guard let data = try? Data(contentsOf: url) else { return }

        let service = ImportExportService()

        if url.pathExtension.lowercased() == "json" {
            if let snapshot = try? await service.importJSONBackup(data) {
                await MainActor.run {
                    store.editions = snapshot.editions
                    store.orders = snapshot.orders
                    store.watchEvents = snapshot.watchEvents
                    store.transactions = snapshot.transactions
                    store.storageLocations = snapshot.storageLocations
                    store.loanRecords = snapshot.loanRecords
                    store.showToast("Backup imported", systemImage: "checkmark.circle.fill")
                }
            }
        } else if url.pathExtension.lowercased() == "csv" {
            if let csv = String(data: data, encoding: .utf8) {
                let (newEditions, importResult) = await service.importCSV(
                    csv,
                    duplicateMode: .skipDuplicates,
                    existing: store.editions
                )
                await MainActor.run {
                    store.editions.append(contentsOf: newEditions)
                    store.showToast("Imported \(importResult.addedCount) items", systemImage: "checkmark.circle.fill")
                }
            }
        }
    }
}

// MARK: - Profile Stats Summary

private struct ProfileStatsSummary: View {
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 3) {
                    Text("\(store.summary.totalOwned)")
                        .font(.largeTitle.bold().monospacedDigit())
                        .foregroundStyle(.white)
                    Text("Items in Vault")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if store.summary.estimatedCollectionValue > 0 {
                    VStack(alignment: .trailing, spacing: 3) {
                        Text(String(format: "$%.0f", store.summary.estimatedCollectionValue))
                            .font(.title2.bold().monospacedDigit())
                            .foregroundStyle(Color(hex: "#FFD54F"))
                        Text("Est. Value")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(.vertical, 6)
    }
}

// MARK: - Share Sheet

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uvc: UIActivityViewController, context: Context) {}
}
