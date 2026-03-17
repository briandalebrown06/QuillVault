import SwiftUI

struct MainTabView: View {
    @EnvironmentObject private var store: VaultStore
    @State private var selectedTab: Tab = .dashboard

    enum Tab: String, CaseIterable {
        case dashboard, collection, wishlist, orders, profile

        var title: String {
            switch self {
            case .dashboard: return "Vault"
            case .collection: return "Collection"
            case .wishlist: return "Wishlist"
            case .orders: return "Orders"
            case .profile: return "Profile"
            }
        }

        var systemImage: String {
            switch self {
            case .dashboard: return "chart.bar.fill"
            case .collection: return "opticaldisc.fill"
            case .wishlist: return "heart.fill"
            case .orders: return "cart.fill"
            case .profile: return "person.fill"
            }
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            DashboardHomeView()
                .tabItem { Label(Tab.dashboard.title, systemImage: Tab.dashboard.systemImage) }
                .tag(Tab.dashboard)

            CollectionHomeView()
                .tabItem { Label(Tab.collection.title, systemImage: Tab.collection.systemImage) }
                .tag(Tab.collection)

            WishlistHomeView()
                .tabItem { Label(Tab.wishlist.title, systemImage: Tab.wishlist.systemImage) }
                .tag(Tab.wishlist)

            OrdersHomeView()
                .tabItem { Label(Tab.orders.title, systemImage: Tab.orders.systemImage) }
                .tag(Tab.orders)

            ProfileHomeView()
                .tabItem { Label(Tab.profile.title, systemImage: Tab.profile.systemImage) }
                .tag(Tab.profile)
        }
        .tint(Color(hex: "#90CAF9"))
    }
}
