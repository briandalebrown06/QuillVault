import SwiftUI

// MARK: - SmartCollectionsHomeView

struct SmartCollectionsHomeView: View {
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        NavigationStack {
            List {
                ForEach(SmartCollectionKind.allCases, id: \.self) { kind in
                    let count = store.editions(for: kind).count
                    NavigationLink(destination: SmartCollectionView(kind: kind)) {
                        SmartCollectionListRow(kind: kind, count: count)
                    }
                    .disabled(count == 0)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black)
            .navigationTitle("Smart Collections")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

private struct SmartCollectionListRow: View {
    let kind: SmartCollectionKind
    let count: Int

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: kind.systemImage)
                .font(.title3)
                .foregroundStyle(Color(hex: "#90CAF9"))
                .frame(width: 32)

            VStack(alignment: .leading, spacing: 4) {
                Text(kind.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(count > 0 ? .white : .secondary)

                Text(kind.description)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer()

            Text("\(count)")
                .font(.subheadline.monospacedDigit())
                .foregroundStyle(count > 0 ? Color(hex: "#90CAF9") : .tertiary)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - SmartCollectionView

struct SmartCollectionView: View {
    let kind: SmartCollectionKind
    @EnvironmentObject private var store: VaultStore

    private var editions: [MovieEdition] {
        store.editions(for: kind)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 10) {
                // Description card
                HStack(spacing: 12) {
                    Image(systemName: kind.systemImage)
                        .font(.title2)
                        .foregroundStyle(Color(hex: "#90CAF9"))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(kind.displayName)
                            .font(.headline)
                            .foregroundStyle(.white)
                        Text(kind.description)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    Spacer()
                    Text("\(editions.count)")
                        .font(.title2.bold().monospacedDigit())
                        .foregroundStyle(Color(hex: "#90CAF9"))
                }
                .padding(16)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .padding(.horizontal, 16)

                // Items
                if editions.isEmpty {
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 40))
                            .foregroundStyle(Color(hex: "#A5D6A7"))
                        Text("Nothing here right now")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 60)
                } else {
                    LazyVStack(spacing: 8) {
                        ForEach(editions) { edition in
                            NavigationLink(destination: ItemDetailView(edition: edition)) {
                                CollectorCard(edition: edition)
                            }
                            .buttonStyle(.plain)
                            .padding(.horizontal, 16)
                        }
                    }
                }
            }
            .padding(.top, 16)
            .padding(.bottom, 100)
        }
        .navigationTitle(kind.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .background(Color.black.ignoresSafeArea())
    }
}
