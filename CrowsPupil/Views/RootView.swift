import SwiftUI

struct RootView: View {
    var body: some View {
        TabView {
            TelemetryView(source: MockTelemetrySource())
                .tabItem { Label("Monitor", systemImage: "gauge.with.dots.needle.67percent") }

            ShotListView(presets: .documentaryDefaults)
                .tabItem { Label("Shots", systemImage: "list.bullet") }

            PreflightChecklistView()
                .tabItem { Label("Pre-Flight", systemImage: "checklist") }
        }
        .tint(Theme.accent)
        .preferredColorScheme(.dark)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor.black
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    RootView()
}
