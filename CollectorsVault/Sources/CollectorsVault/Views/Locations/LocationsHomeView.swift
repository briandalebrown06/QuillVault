import SwiftUI

// MARK: - LocationsHomeView

struct LocationsHomeView: View {
    @EnvironmentObject private var store: VaultStore
    @State private var showAddSheet = false
    @State private var editingLocation: StorageLocation?

    var body: some View {
        NavigationStack {
            List {
                ForEach(store.storageLocations) { location in
                    NavigationLink(destination: LocationDetailView(location: location)) {
                        LocationRow(location: location)
                    }
                }
                .onDelete { indexSet in
                    for index in indexSet {
                        store.deleteLocation(id: store.storageLocations[index].id)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black)
            .navigationTitle("Locations")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAddSheet = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                LocationEditorView(mode: .new)
            }
        }
    }
}

// MARK: - Location Row

private struct LocationRow: View {
    let location: StorageLocation
    @EnvironmentObject private var store: VaultStore

    private var itemCount: Int {
        store.editions.filter { $0.storageLocationID == location.id }.count
    }

    private var backlogCount: Int {
        store.editions.filter {
            $0.storageLocationID == location.id && $0.watchStatus == .unwatched && $0.collectionStatus == .owned
        }.count
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(location.displayTitle)
                .font(.headline)
                .foregroundStyle(.white)

            if let address = location.fullAddress as String?, address != location.name {
                Text(address)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            HStack(spacing: 12) {
                Label("\(itemCount) items", systemImage: "opticaldisc.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                if backlogCount > 0 {
                    Label("\(backlogCount) unwatched", systemImage: "tray.fill")
                        .font(.caption)
                        .foregroundStyle(Color(hex: "#FFB74D"))
                }
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - LocationDetailView

struct LocationDetailView: View {
    let location: StorageLocation
    @EnvironmentObject private var store: VaultStore

    private var items: [MovieEdition] {
        store.editions.filter { $0.storageLocationID == location.id }
    }

    private var totalValue: Double {
        items.compactMap(\.effectiveValue).reduce(0, +)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Stats header
                HStack(spacing: 10) {
                    MetricTileSmall(value: "\(items.count)", label: "Items", accent: "#90CAF9")
                    MetricTileSmall(
                        value: items.filter { $0.watchStatus == .unwatched }.count.description,
                        label: "Unwatched",
                        accent: "#FFB74D"
                    )
                    MetricTileSmall(
                        value: totalValue > 0 ? String(format: "$%.0f", totalValue) : "—",
                        label: "Value",
                        accent: "#FFD54F"
                    )
                }
                .padding(.horizontal, 16)

                // Items
                LazyVStack(spacing: 8) {
                    ForEach(items) { edition in
                        NavigationLink(destination: ItemDetailView(edition: edition)) {
                            CollectorCard(edition: edition)
                        }
                        .buttonStyle(.plain)
                        .padding(.horizontal, 16)
                    }
                }
                .padding(.bottom, 100)
            }
            .padding(.top, 16)
        }
        .navigationTitle(location.displayTitle)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black.ignoresSafeArea())
    }
}

private struct MetricTileSmall: View {
    let value: String
    let label: String
    let accent: String

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(Color(hex: accent))
            Text(label)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(Color(hex: accent).opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

// MARK: - Location Editor

struct LocationEditorView: View {
    enum Mode { case new; case edit(StorageLocation) }
    let mode: Mode
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: VaultStore

    @State private var name = ""
    @State private var room = ""
    @State private var shelf = ""
    @State private var bin = ""
    @State private var notes = ""

    var body: some View {
        NavigationStack {
            Form {
                Section("Name") {
                    TextField("Location name", text: $name)
                }
                Section("Physical Address") {
                    TextField("Room", text: $room)
                    TextField("Shelf", text: $shelf)
                    TextField("Bin", text: $bin)
                }
                Section {
                    TextField("Notes", text: $notes, axis: .vertical)
                }
            }
            .navigationTitle(mode.isNew ? "New Location" : "Edit Location")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let location = StorageLocation(
                            name: name,
                            room: room.isEmpty ? nil : room,
                            shelf: shelf.isEmpty ? nil : shelf,
                            bin: bin.isEmpty ? nil : bin,
                            notes: notes.isEmpty ? nil : notes
                        )
                        store.addLocation(location)
                        dismiss()
                    }
                    .disabled(name.isEmpty)
                }
            }
        }
    }
}

extension LocationEditorView.Mode {
    var isNew: Bool { if case .new = self { return true }; return false }
}
