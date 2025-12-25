import SwiftUI
import Combine

class PlaneConfig: ObservableObject {
    private let logger = LoggerService.shared
    @Published var color: Color = .blue {
        didSet {
            if !isLoading {
                save()
            }
        }
    }
    @Published var size: CGFloat = 40.0 {
        didSet {
            if !isLoading {
                save()
            }
        }
    }
    @Published var baseSpeed: CGFloat = 200.0 {
        didSet {
            if !isLoading {
                save()
            }
        }
    }
    @Published var sensitivity: CGFloat = 800.0 {
        didSet {
            if !isLoading {
                save()
            }
        }
    }
    
    static let shared = PlaneConfig()
    private var isLoading = false
    
    private init() {
        isLoading = true
        load()
        isLoading = false
    }
    
    private func save() {
        let uiColor = UIColor(color)
        var red: CGFloat = 0
        var green: CGFloat = 0
        var blue: CGFloat = 0
        var alpha: CGFloat = 0
        uiColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        
        UserDefaults.standard.set(red, forKey: "planeColorRed")
        UserDefaults.standard.set(green, forKey: "planeColorGreen")
        UserDefaults.standard.set(blue, forKey: "planeColorBlue")
        UserDefaults.standard.set(alpha, forKey: "planeColorAlpha")
        
        UserDefaults.standard.set(size, forKey: "planeSize")
        UserDefaults.standard.set(baseSpeed, forKey: "planeBaseSpeed")
        UserDefaults.standard.set(sensitivity, forKey: "planeSensitivity")
        
        logger.debug("Plane config saved")
    }
    
    private func load() {
        if UserDefaults.standard.object(forKey: "planeColorRed") != nil {
            let red = UserDefaults.standard.double(forKey: "planeColorRed")
            let green = UserDefaults.standard.double(forKey: "planeColorGreen")
            let blue = UserDefaults.standard.double(forKey: "planeColorBlue")
            let alpha = UserDefaults.standard.double(forKey: "planeColorAlpha")
            
            color = Color(
                red: red,
                green: green,
                blue: blue,
                opacity: alpha > 0 ? alpha : 1.0
            )
        }
        
        if UserDefaults.standard.object(forKey: "planeSize") != nil {
            let savedSize = UserDefaults.standard.double(forKey: "planeSize")
            if savedSize > 0 {
                size = savedSize
            }
        }
        
        if UserDefaults.standard.object(forKey: "planeBaseSpeed") != nil {
            let savedSpeed = UserDefaults.standard.double(forKey: "planeBaseSpeed")
            if savedSpeed > 0 {
                baseSpeed = savedSpeed
            }
        }
        
        if UserDefaults.standard.object(forKey: "planeSensitivity") != nil {
            let savedSensitivity = UserDefaults.standard.double(forKey: "planeSensitivity")
            if savedSensitivity > 0 {
                sensitivity = savedSensitivity
            }
        }
        
        logger.logDataOperation("Plane Config Loaded", details: [
            "size": String(format: "%.1f", size) as Any,
            "speed": String(format: "%.1f", baseSpeed) as Any,
            "sensitivity": String(format: "%.1f", sensitivity) as Any
        ])
    }
}

