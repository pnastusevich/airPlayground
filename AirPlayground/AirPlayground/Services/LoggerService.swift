
import Foundation
import os.log

@MainActor
final class LoggerService {
    static let shared = LoggerService()
    
    private let logger = Logger(subsystem: "com.airplayground", category: "App")
    
    private init() {}
    
    
    func debug(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = (file as NSString).lastPathComponent
        logger.debug("[DEBUG] \(fileName):\(line) \(function) - \(message)")
    }
    
    func info(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = (file as NSString).lastPathComponent
        logger.info("[INFO] \(fileName):\(line) \(function) - \(message)")
    }
    
    func warning(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = (file as NSString).lastPathComponent
        logger.warning("[WARNING] \(fileName):\(line) \(function) - \(message)")
    }
    
    func error(_ message: String, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = (file as NSString).lastPathComponent
        logger.error("[ERROR] \(fileName):\(line) \(function) - \(message)")
    }
        
    func logGameEvent(_ event: String, details: [String: Any] = [:]) {
        let detailsString = details.map { "\($0.key): \($0.value)" }.joined(separator: ", ")
        info("Game Event: \(event)\(detailsString.isEmpty ? "" : " - \(detailsString)")")
    }
    
    func logUserAction(_ action: String, details: [String: Any] = [:]) {
        let detailsString = details.map { "\($0.key): \($0.value)" }.joined(separator: ", ")
        info("User Action: \(action)\(detailsString.isEmpty ? "" : " - \(detailsString)")")
    }
    
    func logDataOperation(_ operation: String, details: [String: Any] = [:]) {
        let detailsString = details.map { "\($0.key): \($0.value)" }.joined(separator: ", ")
        debug("Data Operation: \(operation)\(detailsString.isEmpty ? "" : " - \(detailsString)")")
    }
}

