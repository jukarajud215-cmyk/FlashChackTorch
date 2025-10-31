// Features/Modes/MusicSync/MusicSyncViewModel.swift

import Foundation
import Combine

class MusicSyncViewModel: ObservableObject {
    
    @Published var isListening: Bool = false
    @Published var sensitivity: Float = 0.05
    @Published var currentSoundLevel: Float = 0.0
    
    private let audioAnalyzer = AudioAnalyzer()
    private let flashlightManager = FlashlightManager.shared
    private let hapticManager = HapticManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    init() {
        audioAnalyzer.$soundLevel
            .sink { [weak self] level in
                self?.handleSoundLevel(level)
            }
            .store(in: &cancellables)
    }
    
    func toggleListening() {
        isListening.toggle()
        
        if isListening {
            audioAnalyzer.start()
            hapticManager.notification(type: .success)
        } else {
            audioAnalyzer.stop()
            flashlightManager.turnOff()
            hapticManager.notification(type: .warning)
        }
    }
    
    private func handleSoundLevel(_ level: Float) {
        self.currentSoundLevel = level
        
        if level > sensitivity {
            flashlightManager.setBrightness(level: 1.0)
        } else {
            flashlightManager.turnOff()
        }
    }
    
    func cleanup() {
        if isListening {
            audioAnalyzer.stop()
            flashlightManager.turnOff()
        }
    }
}
