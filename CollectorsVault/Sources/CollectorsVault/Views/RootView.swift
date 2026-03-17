import SwiftUI

/// The top-level view. Orchestrates the loading → app transition.
///
/// This is the safe boot pattern:
///   1. App launches into a lightweight LoadingView
///   2. VaultStore performs async data load (no blocking main thread at launch)
///   3. Once isLoading == false, transition to MainTabView
///   4. If a load error occurred, show an error state with recovery option
struct RootView: View {
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        ZStack {
            if store.isLoading {
                LoadingView()
                    .transition(.opacity)
            } else if let error = store.loadError {
                LoadErrorView(errorMessage: error)
                    .transition(.opacity)
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.4), value: store.isLoading)
        .task {
            await store.loadVault()
        }
        .overlay(alignment: .bottom) {
            if let message = store.toastMessage {
                ToastView(message: message, systemImage: store.toastSystemImage ?? "checkmark.circle.fill")
                    .padding(.bottom, 90)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .animation(.spring(response: 0.4), value: store.toastMessage)
            }
        }
    }
}

// MARK: - Load Error View

private struct LoadErrorView: View {
    let errorMessage: String
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 56))
                    .foregroundStyle(.red)

                VStack(spacing: 8) {
                    Text("Vault Failed to Open")
                        .font(.title2.bold())
                        .foregroundStyle(.white)

                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                VStack(spacing: 12) {
                    Button {
                        Task { await store.loadVault() }
                    } label: {
                        Label("Retry", systemImage: "arrow.counterclockwise")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)

                    Button("Load Sample Data") {
                        store.loadSampleData()
                    }
                    .buttonStyle(.bordered)
                    .tint(.secondary)
                }
                .padding(.horizontal, 48)
            }
        }
    }
}
