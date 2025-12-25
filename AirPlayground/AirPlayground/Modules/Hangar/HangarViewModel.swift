import SwiftUI
import Combine

@MainActor
final class HangarViewModel: ObservableObject {
    private let logger = LoggerService.shared
    @Published var config: PlaneConfig
    @Published var planeColor: Color = .blue
    @Published var planeSize: CGFloat = 40.0
    @Published var baseSpeed: CGFloat = 200.0
    @Published var sensitivity: CGFloat = 800.0
    
    private var configCancellables = Set<AnyCancellable>()
    
    init() {
        self.config = PlaneConfig.shared
        updateConfigInfo()
        
        config.$color
            .assign(to: \.planeColor, on: self)
            .store(in: &configCancellables)
        
        config.$size
            .assign(to: \.planeSize, on: self)
            .store(in: &configCancellables)
        
        config.$baseSpeed
            .assign(to: \.baseSpeed, on: self)
            .store(in: &configCancellables)
        
        config.$sensitivity
            .assign(to: \.sensitivity, on: self)
            .store(in: &configCancellables)
    }
    
    private func updateConfigInfo() {
        planeColor = config.color
        planeSize = config.size
        baseSpeed = config.baseSpeed
        sensitivity = config.sensitivity
    }
    
    func updateColor(_ color: Color) {
        config.color = color
        logger.logUserAction("Plane Color Changed")
    }
    
    func updateSize(_ size: CGFloat) {
        config.size = size
        logger.logUserAction("Plane Size Changed", details: ["size": String(format: "%.1f", size)])
    }
    
    func updateSpeed(_ speed: CGFloat) {
        config.baseSpeed = speed
        logger.logUserAction("Flight Speed Changed", details: ["speed": String(format: "%.1f", speed)])
    }
    
    func updateSensitivity(_ sensitivity: CGFloat) {
        config.sensitivity = sensitivity
        logger.logUserAction("Sensitivity Changed", details: ["sensitivity": String(format: "%.1f", sensitivity)])
    }
}

