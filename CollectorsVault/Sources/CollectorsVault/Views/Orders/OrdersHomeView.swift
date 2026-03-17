import SwiftUI

// MARK: - OrdersHomeView

struct OrdersHomeView: View {
    @EnvironmentObject private var store: VaultStore
    @State private var showAddSheet = false
    @State private var selectedSegment: Segment = .active

    enum Segment: String, CaseIterable, Identifiable {
        case active = "Active"
        case delivered = "Delivered"

        var id: String { rawValue }
    }

    private var activeOrders: [OrderItem] {
        store.orders.filter(\.isActive).sorted {
            ($0.releaseDate ?? .distantFuture) < ($1.releaseDate ?? .distantFuture)
        }
    }

    private var deliveredOrders: [OrderItem] {
        store.orders.filter { !$0.isActive }.sorted {
            ($0.deliveredDate ?? $0.orderDate) > ($1.deliveredDate ?? $1.orderDate)
        }
    }

    private var groupedActive: [String: [OrderItem]] {
        Dictionary(grouping: activeOrders) { order in
            order.releaseMonthDisplay ?? "Unknown"
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Pressure summary
                if store.summary.preorderPressureThisMonth > 0 {
                    PressureBanner(amount: store.summary.preorderPressureThisMonth)
                }

                // Segment control
                Picker("", selection: $selectedSegment) {
                    ForEach(Segment.allCases) { seg in Text(seg.rawValue).tag(seg) }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)

                // Content
                if selectedSegment == .active {
                    if activeOrders.isEmpty {
                        EmptyOrdersView()
                    } else {
                        ActiveOrdersList(orders: activeOrders)
                    }
                } else {
                    DeliveredOrdersList(orders: deliveredOrders)
                }
            }
            .navigationTitle("Orders")
            .navigationBarTitleDisplayMode(.large)
            .background(Color.black.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button { showAddSheet = true } label: { Image(systemName: "plus") }
                }
            }
            .sheet(isPresented: $showAddSheet) {
                OrderEditorView(mode: .new)
            }
        }
    }
}

// MARK: - Pressure Banner

private struct PressureBanner: View {
    let amount: Double

    var body: some View {
        HStack {
            Image(systemName: "calendar.badge.exclamationmark")
                .foregroundStyle(Color(hex: "#FFB74D"))
            Text(String(format: "$%.2f estimated this month", amount))
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.white)
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(hex: "#FFB74D").opacity(0.1))
    }
}

// MARK: - Active Orders List

private struct ActiveOrdersList: View {
    let orders: [OrderItem]

    private var grouped: [(key: String, value: [OrderItem])] {
        let dict = Dictionary(grouping: orders) { $0.releaseMonthDisplay ?? "TBD" }
        return dict.sorted { lhs, rhs in
            let a = lhs.value.first?.releaseDate ?? .distantFuture
            let b = rhs.value.first?.releaseDate ?? .distantFuture
            return a < b
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(grouped, id: \.key) { group in
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(group.key)
                                .font(.footnote.weight(.semibold))
                                .foregroundStyle(.secondary)
                                .textCase(.uppercase)
                            Spacer()
                            let total = group.value.reduce(0) { $0 + $1.totalCost }
                            Text(String(format: "$%.2f", total))
                                .font(.footnote)
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.horizontal, 16)

                        ForEach(group.value) { order in
                            OrderCard(order: order)
                                .padding(.horizontal, 16)
                        }
                    }
                }
            }
            .padding(.bottom, 100)
            .padding(.top, 8)
        }
    }
}

// MARK: - Delivered Orders List

private struct DeliveredOrdersList: View {
    let orders: [OrderItem]

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(orders) { order in
                    OrderCard(order: order)
                        .padding(.horizontal, 16)
                }
            }
            .padding(.bottom, 100)
            .padding(.top, 8)
        }
    }
}

// MARK: - Order Card

struct OrderCard: View {
    let order: OrderItem
    @EnvironmentObject private var store: VaultStore

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(order.displayTitle)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.white)
                        .lineLimit(2)
                    Text(order.retailer)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 4) {
                    Text(String(format: "$%.2f", order.totalCost))
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.white)

                    StatusBadge(status: order.orderStatus)
                }
            }

            HStack(spacing: 16) {
                if let days = order.daysUntilRelease {
                    Label("\(days)d until release", systemImage: "calendar")
                        .font(.caption)
                        .foregroundStyle(order.isReleasingSoon ? Color(hex: "#FFB74D") : .secondary)
                }
                if let release = order.releaseMonthDisplay {
                    Label(release, systemImage: "calendar.badge.clock")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }

            if order.isActive {
                HStack(spacing: 8) {
                    Button("Mark Delivered") {
                        store.convertOrderToOwned(order)
                    }
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color(hex: "#A5D6A7").opacity(0.15))
                    .foregroundStyle(Color(hex: "#A5D6A7"))
                    .clipShape(Capsule())
                }
            }
        }
        .padding(14)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

private struct StatusBadge: View {
    let status: OrderStatus

    var color: Color {
        switch status {
        case .preorder: return Color(hex: "#CE93D8")
        case .ordered: return Color(hex: "#64B5F6")
        case .shipped: return Color(hex: "#FFB74D")
        case .delivered: return Color(hex: "#A5D6A7")
        case .cancelled, .refunded: return .secondary
        }
    }

    var body: some View {
        Text(status.rawValue)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .foregroundStyle(color)
            .clipShape(Capsule())
    }
}

// MARK: - Empty State

private struct EmptyOrdersView: View {
    var body: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "cart")
                .font(.system(size: 48))
                .foregroundStyle(.tertiary)
            Text("No active orders")
                .font(.headline)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Order Editor (stub)

struct OrderEditorView: View {
    enum Mode { case new; case edit(OrderItem) }
    let mode: Mode
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var store: VaultStore

    @State private var title = ""
    @State private var editionTitle = ""
    @State private var retailer = ""
    @State private var price = ""
    @State private var status: OrderStatus = .preorder
    @State private var releaseDate = Date()
    @State private var hasRelease = false

    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Title", text: $title)
                    TextField("Edition", text: $editionTitle)
                }
                Section("Order") {
                    TextField("Retailer", text: $retailer)
                    TextField("Price", text: $price)
                        .keyboardType(.decimalPad)
                    Picker("Status", selection: $status) {
                        ForEach(OrderStatus.allCases) { s in Text(s.rawValue).tag(s) }
                    }
                }
                Section {
                    Toggle("Has Release Date", isOn: $hasRelease)
                    if hasRelease { DatePicker("Release", selection: $releaseDate, displayedComponents: .date) }
                }
            }
            .navigationTitle("New Order")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let order = OrderItem(
                            title: title,
                            editionTitle: editionTitle.isEmpty ? nil : editionTitle,
                            retailer: retailer,
                            orderStatus: status,
                            releaseDate: hasRelease ? releaseDate : nil,
                            price: Double(price) ?? 0
                        )
                        store.addOrder(order)
                        dismiss()
                    }
                    .disabled(title.isEmpty || retailer.isEmpty)
                }
            }
        }
    }
}
