import SwiftUI
import Combine

@MainActor
final class TrainingViewModel: ObservableObject {
    private let logger = LoggerService.shared
    @Published var planeState = PlaneState()
    @Published var isFlying: Bool = false
    @Published var speed: CGFloat = 1.0
    @Published var isGravityEnabled: Bool = true
    @Published var obstacles: [Obstacle] = []
    @Published var isTouching: Bool = false
    @Published var planeColor: Color = .blue
    @Published var planeSize: CGFloat = 40.0
    
    private var physics = PlanePhysics()
    private var configCancellables = Set<AnyCancellable>()
    private var updateTask: Task<Void, Never>?
    private var screenHeight: CGFloat = 800.0
    private var screenWidth: CGFloat = 400.0
    private var lastUpdateTime: Date?
    private var lastObstacleTime: Date?
    private var obstacleSpeed: CGFloat = 200.0
    private var obstacleSpawnInterval: TimeInterval = 2.0
    private let config = PlaneConfig.shared
    
    init() {
        updateConfigInfo()
        config.$color
            .assign(to: \.planeColor, on: self)
            .store(in: &configCancellables)
        config.$size
            .assign(to: \.planeSize, on: self)
            .store(in: &configCancellables)
    }
    
    private func updateConfigInfo() {
        planeColor = config.color
        planeSize = config.size
    }
    
    func startFlight() {
        guard !isFlying else { return }
        
        isFlying = true
        obstacles = []
        lastUpdateTime = Date()
        lastObstacleTime = Date()
        
        logger.logUserAction("Training Flight Started", details: [
            "speed": String(format: "%.2f", speed),
            "gravityEnabled": isGravityEnabled
        ])
        
        updateTask = Task {
            while !Task.isCancelled && isFlying {
                await updateFlight()
                try? await Task.sleep(nanoseconds: 16_666_666) // ~60 FPS
            }
        }
    }
    
    func stopFlight() {
        isFlying = false
        updateTask?.cancel()
        updateTask = nil
        
        logger.logUserAction("Training Flight Stopped")
    }
    
    func resetPosition() {
        planeState.reset()
        obstacles = []
        logger.logUserAction("Training Position Reset")
    }
    
    func setSpeed(_ value: CGFloat) {
        speed = value
        logger.debug("Training speed changed - speed: \(String(format: "%.2f", speed))")
    }
    
    func setGravityEnabled(_ enabled: Bool) {
        isGravityEnabled = enabled
        physics.isGravityEnabled = enabled
        logger.logUserAction("Gravity Toggled", details: ["enabled": enabled])
    }
    
    func setScreenHeight(_ height: CGFloat) {
        screenHeight = height
    }
    
    func setScreenWidth(_ width: CGFloat) {
        screenWidth = width
    }
    
    func applyLift(_ lift: CGFloat) {
        physics.setLift(lift * config.sensitivity)
    }
    
    func setTouching(_ touching: Bool) {
        isTouching = touching
        applyLift(touching ? 1.0 : 0.0)
    }
    
    private func updateFlight() async {
        guard let lastTime = lastUpdateTime else {
            lastUpdateTime = Date()
            return
        }
        
        let currentTime = Date()
        let deltaTime = currentTime.timeIntervalSince(lastTime) * Double(speed)
        lastUpdateTime = currentTime
        
        planeState.update(
            deltaTime: deltaTime,
            gravity: physics.getGravity(),
            lift: physics.liftForce,
            screenHeight: screenHeight
        )
        
        if let lastObstacleTime = lastObstacleTime {
            if currentTime.timeIntervalSince(lastObstacleTime) >= obstacleSpawnInterval {
                spawnObstacle()
                self.lastObstacleTime = currentTime
            }
        } else {
            lastObstacleTime = currentTime
        }
        
        updateObstacles(deltaTime: deltaTime)
        
        // В режиме тренировки столкновения не заканчивают игру
        // if checkCollisions() {
        //     stopFlight()
        // }
    }
    
    private func spawnObstacle() {
        let gapY = CGFloat.random(in: 0.3...0.7)
        let newObstacle = Obstacle(
            positionX: 1.1,
            gapY: gapY,
            gapHeight: 0.25,
            width: 0.05
        )
        obstacles.append(newObstacle)
    }
    
    private func updateObstacles(deltaTime: TimeInterval) {
        for i in obstacles.indices.reversed() {
            obstacles[i].positionX -= CGFloat(obstacleSpeed * deltaTime) / screenWidth
            
            if obstacles[i].positionX < -0.1 {
                obstacles.remove(at: i)
            }
        }
    }
    
    private func checkCollisions() -> Bool {
        let gameAreaHeight = screenHeight
        let planeY = gameAreaHeight * (1.0 - planeState.positionY)
        let planeX = screenWidth * 0.2
        
        for obstacle in obstacles {
            if obstacle.checkCollision(
                planeX: planeX,
                planeY: planeY,
                planeSize: config.size,
                screenWidth: screenWidth,
                screenHeight: gameAreaHeight
            ) {
                return true
            }
        }
        return false
    }
    
    deinit {
        updateTask?.cancel()
    }
}

