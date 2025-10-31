// Features/Modes/MorseCode/MorseCodeViewModel.swift

import Foundation

class MorseCodeViewModel: ObservableObject {
    
    @Published var inputText: String = ""
    @Published var isTransmitting: Bool = false
    
    private let flashlightManager = FlashlightManager.shared
    private let hapticManager = HapticManager.shared
    
    func startTransmission() {
        guard !inputText.isEmpty else { return }
        isTransmitting = true
        flashlightManager.startMorseCode(for: inputText)
        hapticManager.notification(type: .success)
    }
    
    func stopTransmission() {
        isTransmitting = false
        flashlightManager.turnOff()
        hapticManager.notification(type: .warning)
    }
}
