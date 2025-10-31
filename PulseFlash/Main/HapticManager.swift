// Services/HapticManager.swift

import Foundation
import UIKit

class HapticManager {
    
    static let shared = HapticManager()
    private init() {}
    
    private let settingsManager = SettingsManager.shared
    
    func impact(style: UIImpactFeedbackGenerator.FeedbackStyle) {
        guard settingsManager.hapticFeedbackEnabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }
    
    func notification(type: UINotificationFeedbackGenerator.FeedbackType) {
        guard settingsManager.hapticFeedbackEnabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
}
