import SwiftUI
import Combine

@MainActor
final class ChallengesViewModel: ObservableObject {
    private let logger = LoggerService.shared
    @Published var challenges: [Challenge] = []
    @Published var activeChallenge: Challenge?
    @Published var challengeTime: TimeInterval = 0.0
    @Published var planeState = PlaneState()
    @Published var isChallengeActive: Bool = false
    @Published var isTouching: Bool = false
    @Published var planeColor: Color = .blue
    @Published var planeSize: CGFloat = 40.0
    
    private var physics = PlanePhysics()
    private var configCancellables = Set<AnyCancellable>()
    private var updateTask: Task<Void, Never>?
    private var screenHeight: CGFloat = 800.0
    private var lastUpdateTime: Date?
    private var challengeStartTime: Date?
    private let config = PlaneConfig.shared
    private let completedChallengesKey = "completedChallenges"
    
    init() {
        setupChallenges()
        loadCompletedChallenges()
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
    
    private func setupChallenges() {
        challenges = [
            Challenge(
                title: "Stay in Zone",
                description: "Keep the plane in the center zone for 5 seconds",
                type: .stayInZone(duration: 5.0, zoneY: 0.4, zoneHeight: 0.2)
            ),
            Challenge(
                title: "Altitude",
                description: "Fly above the line for 3 seconds",
                type: .flyAbove(lineY: 0.7, duration: 3.0)
            ),
            Challenge(
                title: "Avoid Ground",
                description: "Don't touch the ground for 10 seconds",
                type: .avoidGround(duration: 10.0)
            ),
            Challenge(
                title: "Low Flight",
                description: "Fly below the line for 4 seconds",
                type: .flyBelow(lineY: 0.3, duration: 4.0)
            ),
            Challenge(
                title: "Narrow Zone",
                description: "Keep the plane in a narrow zone for 7 seconds",
                type: .stayInZone(duration: 7.0, zoneY: 0.5, zoneHeight: 0.1)
            ),
            Challenge(
                title: "High Flight",
                description: "Fly above the line for 5 seconds",
                type: .flyAbove(lineY: 0.8, duration: 5.0)
            ),
            Challenge(
                title: "Altitude Range",
                description: "Keep the plane in the range for 8 seconds",
                type: .stayInRange(minY: 0.3, maxY: 0.7, duration: 8.0)
            ),
            Challenge(
                title: "Quick Altitude Change",
                description: "Reach the target altitude within 3 seconds",
                type: .quickAltitudeChange(targetY: 0.6, duration: 3.0)
            ),
            Challenge(
                title: "Long Flight",
                description: "Don't touch the ground for 15 seconds",
                type: .avoidGround(duration: 15.0)
            ),
            Challenge(
                title: "Middle Zone",
                description: "Keep the plane in the middle zone for 6 seconds",
                type: .stayInZone(duration: 6.0, zoneY: 0.45, zoneHeight: 0.15)
            ),
            Challenge(
                title: "Very Low Flight",
                description: "Fly below the line for 5 seconds",
                type: .flyBelow(lineY: 0.2, duration: 5.0)
            ),
            Challenge(
                title: "Wide Range",
                description: "Keep the plane in a wide range for 10 seconds",
                type: .stayInRange(minY: 0.2, maxY: 0.8, duration: 10.0)
            )
        ]
    }
    
    func startChallenge(_ challenge: Challenge) {
        guard !isChallengeActive else { return }
        
        activeChallenge = challenge
        isChallengeActive = true
        challengeTime = 0.0
        challengeStartTime = Date()
        planeState.reset()
        lastUpdateTime = Date()
        
        logger.logGameEvent("Challenge Started", details: [
            "challengeTitle": challenge.title,
            "isCompleted": challenge.isCompleted
        ])
        
        updateTask = Task {
            while !Task.isCancelled && isChallengeActive {
                await updateChallenge()
                try? await Task.sleep(nanoseconds: 16_666_666)
            }
        }
    }
    
    func stopChallenge() {
        isChallengeActive = false
        updateTask?.cancel()
        updateTask = nil
        
        if let challenge = activeChallenge {
            logger.logGameEvent("Challenge Stopped", details: [
                "challengeTitle": challenge.title,
                "timeSpent": String(format: "%.2f", challengeTime),
                "isCompleted": challenge.isCompleted
            ])
        }
        
        challengeStartTime = nil
    }
    
    func setScreenHeight(_ height: CGFloat) {
        screenHeight = height
    }
    
    func applyLift(_ lift: CGFloat) {
        physics.setLift(lift * config.sensitivity)
    }
    
    func setTouching(_ touching: Bool) {
        isTouching = touching
        applyLift(touching ? 1.0 : 0.0)
    }
    
    private func updateChallenge() async {
        guard let lastTime = lastUpdateTime,
              let startTime = challengeStartTime,
              var challenge = activeChallenge else {
            lastUpdateTime = Date()
            return
        }
        
        let currentTime = Date()
        let deltaTime = currentTime.timeIntervalSince(lastTime)
        lastUpdateTime = currentTime
        challengeTime = currentTime.timeIntervalSince(startTime)
        
        planeState.update(
            deltaTime: deltaTime,
            gravity: physics.getGravity(),
            lift: physics.liftForce,
            screenHeight: screenHeight
        )
        
        var isCompleted = false
        let wasCompleted = challenge.isCompleted
        
        switch challenge.type {
        case .stayInZone(let duration, let zoneY, let zoneHeight):
            let zoneTop = zoneY + zoneHeight
            if planeState.positionY >= zoneY && planeState.positionY <= zoneTop {
                if challengeTime >= duration {
                    isCompleted = true
                }
            } else {
                challengeTime = 0.0
                challengeStartTime = Date()
            }
            challenge.progress = min(1.0, challengeTime / duration)
            
        case .flyAbove(let lineY, let duration):
            if planeState.positionY >= lineY {
                if challengeTime >= duration {
                    isCompleted = true
                }
            } else {
                challengeTime = 0.0
                challengeStartTime = Date()
            }
            challenge.progress = min(1.0, challengeTime / duration)
            
        case .avoidGround(let duration):
            if planeState.positionY <= 0.0 {
                stopChallenge()
                return
            }
            if challengeTime >= duration {
                isCompleted = true
            }
            challenge.progress = min(1.0, challengeTime / duration)
            
        case .flyBelow(let lineY, let duration):
            if planeState.positionY <= lineY {
                if challengeTime >= duration {
                    isCompleted = true
                }
            } else {
                challengeTime = 0.0
                challengeStartTime = Date()
            }
            challenge.progress = min(1.0, challengeTime / duration)
            
        case .stayInRange(let minY, let maxY, let duration):
            if planeState.positionY >= minY && planeState.positionY <= maxY {
                if challengeTime >= duration {
                    isCompleted = true
                }
            } else {
                challengeTime = 0.0
                challengeStartTime = Date()
            }
            challenge.progress = min(1.0, challengeTime / duration)
            
        case .quickAltitudeChange(let targetY, let duration):
            let distance = abs(planeState.positionY - targetY)
            if distance <= 0.05 {
                if challengeTime <= duration {
                    isCompleted = true
                }
            }
            challenge.progress = min(1.0, 1.0 - (distance / 0.5))
        }
        
        if isCompleted && !wasCompleted {
            challenge.isCompleted = true
            if let index = challenges.firstIndex(where: { $0.id == challenge.id }) {
                challenges[index] = challenge
            }
            activeChallenge = challenge
            
            saveCompletedChallenge(challenge.title)
            
            logger.logGameEvent("Challenge Completed", details: [
                "challengeTitle": challenge.title,
                "completionTime": String(format: "%.2f", challengeTime)
            ])
            
            stopChallenge()
        } else {
            activeChallenge = challenge
        }
    }
    
    private func saveCompletedChallenge(_ challengeTitle: String) {
        var completedChallenges = getCompletedChallenges()
        if !completedChallenges.contains(challengeTitle) {
            completedChallenges.append(challengeTitle)
            UserDefaults.standard.set(completedChallenges, forKey: completedChallengesKey)
        }
    }
    
    private func getCompletedChallenges() -> [String] {
        return UserDefaults.standard.stringArray(forKey: completedChallengesKey) ?? []
    }
    
    private func loadCompletedChallenges() {
        let completedChallenges = getCompletedChallenges()
        for index in challenges.indices {
            if completedChallenges.contains(challenges[index].title) {
                challenges[index].isCompleted = true
            }
        }
    }
    
    deinit {
        updateTask?.cancel()
    }
}

