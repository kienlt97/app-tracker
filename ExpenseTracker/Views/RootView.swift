import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("Tổng quan", systemImage: "chart.bar.fill")
                }

            TransactionsView()
                .tabItem {
                    Label("Giao dịch", systemImage: "list.bullet.rectangle.portrait")
                }

            SettingsView()
                .tabItem {
                    Label("Cài đặt", systemImage: "gearshape.fill")
                }
        }
        .tint(Color.accentColor)
    }
}
