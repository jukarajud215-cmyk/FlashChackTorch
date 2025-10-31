// Features/Settings/SettingsViewModel.swift

import Foundation
import Combine

class SettingsViewModel: ObservableObject {
    
    @Published var defaultBrightness: Float = 1.0
    @Published var timerDurations: [Int] = [1, 5, 10]
    @Published var hapticsEnabled: Bool = true // НОВОЕ СВОЙСТВО
    
    private var settingsManager = SettingsManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        settingsManager.$defaultBrightness
            .assign(to: \.defaultBrightness, on: self)
            .store(in: &cancellables)
            
        settingsManager.$timerDurations
            .assign(to: \.timerDurations, on: self)
            .store(in: &cancellables)
            
        // Подписываемся на новое свойство
        settingsManager.$hapticFeedbackEnabled
            .assign(to: \.hapticsEnabled, on: self)
            .store(in: &cancellables)
    }
    
    func updateBrightness(_ newBrightness: Float) {
        settingsManager.defaultBrightness = newBrightness
    }
    
    func updateTimer(at index: Int, with value: Int) {
        settingsManager.updateTimer(at: index, with: value)
    }
    
    // Новый метод для обновления состояния haptics
    func toggleHaptics() {
        settingsManager.hapticFeedbackEnabled.toggle()
    }
}
