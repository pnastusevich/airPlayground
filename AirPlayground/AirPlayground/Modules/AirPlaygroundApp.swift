import SwiftUI

@main
struct AirPlaygroundApp: App {
    init() {
        let logger = LoggerService.shared
        logger.info("AirPlayground App Launched")
    }
    
    var body: some Scene {
        WindowGroup {
            MainTabView()
        }
    }
}
