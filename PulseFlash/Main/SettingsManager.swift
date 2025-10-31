// Services/SettingsManager.swift

import Foundation
import Combine

class SettingsManager: ObservableObject {
    
    static let shared = SettingsManager()
    
    let timersChanged = PassthroughSubject<Void, Never>()

    @Published var defaultBrightness: Float {
        didSet { UserDefaults.standard.set(defaultBrightness, forKey: "defaultBrightness") }
    }
    
    @Published var timerDurations: [Int] {
        didSet {
            UserDefaults.standard.set(timerDurations, forKey: "timerDurations")
            timersChanged.send()
        }
    }
    
    // НОВОЕ СВОЙСТВО
    @Published var hapticFeedbackEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticFeedbackEnabled, forKey: "hapticFeedbackEnabled") }
    }
    
    private init() {
        self.defaultBrightness = UserDefaults.standard.object(forKey: "defaultBrightness") as? Float ?? 1.0
        self.timerDurations = UserDefaults.standard.object(forKey: "timerDurations") as? [Int] ?? [1, 5, 10]
        self.hapticFeedbackEnabled = UserDefaults.standard.object(forKey: "hapticFeedbackEnabled") as? Bool ?? true
    }
    
    func updateTimer(at index: Int, with value: Int) {
        guard timerDurations.indices.contains(index) else { return }
        var newDurations = timerDurations
        newDurations[index] = value
        self.timerDurations = newDurations.sorted()
    }
}
