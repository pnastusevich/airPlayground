import SwiftUI
import Combine

final class AppCoordinator: ObservableObject {
    @Published var selectedTab: Int = 0
    
    func selectTab(_ index: Int) {
        selectedTab = index
    }
}

