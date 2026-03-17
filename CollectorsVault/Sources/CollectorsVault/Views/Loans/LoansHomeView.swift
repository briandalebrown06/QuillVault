import SwiftUI

struct LoansHomeView: View {
    @EnvironmentObject private var store: VaultStore

    private var activeLoans: [LoanRecord] {
        store.loanRecords.filter { !$0.isReturned }
    }

    private var overdueLoans: [LoanRecord] {
        activeLoans.filter(\.isOverdue)
    }

    private var currentLoans: [LoanRecord] {
        activeLoans.filter { !$0.isOverdue }
    }

    var body: some View {
        NavigationStack {
            List {
                if !overdueLoans.isEmpty {
                    Section {
                        ForEach(overdueLoans) { loan in
                            LoanRow(loan: loan, isOverdue: true)
                        }
                    } header: {
                        Label("Overdue", systemImage: "exclamationmark.circle.fill")
                            .foregroundStyle(Color(hex: "#EF5350"))
                    }
                }

                if !currentLoans.isEmpty {
                    Section("Active Loans") {
                        ForEach(currentLoans) { loan in
                            LoanRow(loan: loan, isOverdue: false)
                        }
                    }
                }

                let returned = store.loanRecords.filter(\.isReturned)
                if !returned.isEmpty {
                    Section("Returned") {
                        ForEach(returned.prefix(20)) { loan in
                            LoanRow(loan: loan, isOverdue: false)
                        }
                    }
                }

                if store.loanRecords.isEmpty {
                    Section {
                        Text("No loans recorded.")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color.black)
            .navigationTitle("Loans")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - Loan Row

private struct LoanRow: View {
    let loan: LoanRecord
    let isOverdue: Bool
    @EnvironmentObject private var store: VaultStore

    private var edition: MovieEdition? {
        store.editions.first(where: { $0.id == loan.editionID })
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text(edition?.title ?? "Unknown Title")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.white)

                Text("Loaned to \(loan.friendName)")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                HStack(spacing: 8) {
                    Text("Since \(loan.formattedLoanDate)")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)

                    if let due = loan.formattedDueDate {
                        Text("· Due \(due)")
                            .font(.caption2)
                            .foregroundStyle(isOverdue ? Color(hex: "#EF5350") : .tertiary)
                    }
                }
            }

            Spacer()

            if !loan.isReturned {
                Button("Returned") {
                    store.returnLoan(recordID: loan.id)
                }
                .font(.caption.weight(.semibold))
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color(hex: "#A5D6A7").opacity(0.15))
                .foregroundStyle(Color(hex: "#A5D6A7"))
                .clipShape(Capsule())
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}
