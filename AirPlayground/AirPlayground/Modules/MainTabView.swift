import SwiftUI

struct MainTabView: View {
    @StateObject private var coordinator = AppCoordinator()
    
    var body: some View {
        TabView(selection: $coordinator.selectedTab) {
            FlightView()
                .tabItem {
                    Label("Flight", systemImage: "airplane")
                }
                .tag(0)
            
            TrainingView()
                .tabItem {
                    Label("Training", systemImage: "figure.run")
                }
                .tag(1)
            
            ChallengesView()
                .tabItem {
                    Label("Challenges", systemImage: "target")
                }
                .tag(2)
            
            HangarView()
                .tabItem {
                    Label("Hangar", systemImage: "wrench.and.screwdriver")
                }
                .tag(3)
            
            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(4)
        }
        .environmentObject(coordinator)
    }
}

#Preview {
    MainTabView()
}
