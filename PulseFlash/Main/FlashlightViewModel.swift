// Features/Flashlight/FlashlightViewModel.swift

import Foundation
import Combine

enum FlashlightMode: CaseIterable {
    case constant
    case pulse
    case sos
    case strobe
}

class FlashlightViewModel: ObservableObject {
    
    @Published var isFlashlightOn: Bool = false {
        didSet {
            // Гарантированно обновляем состояние при любом изменении
            updateFlashlightState()
            // Если выключили свет, сбрасываем таймер
            if !isFlashlightOn {
                stopTimer()
            }
        }
    }
    
    @Published var selectedMode: FlashlightMode = .constant {
        didSet {
            // Гарантированно обновляем состояние при смене режима
            updateFlashlightState()
        }
    }
    
    @Published var brightness: Float = 1.0
    @Published var strobeFrequency: Double = 10.0
    
    @Published var timerDurations: [Int] = []
    @Published var activeTimer: Timer?
    @Published var timeRemaining: Int = 0
    @Published var activeTimerDuration: Int? = nil
    
    private let flashlightManager = FlashlightManager.shared
    private let settingsManager = SettingsManager.shared
    private let hapticManager = HapticManager.shared
    private var cancellables = Set<AnyCancellable>()

    init() {
        self.brightness = settingsManager.defaultBrightness
        self.isFlashlightOn = flashlightManager.isOn
        
        self.timerDurations = settingsManager.timerDurations
        settingsManager.timersChanged
            .sink { [weak self] in
                self?.timerDurations = self?.settingsManager.timerDurations ?? []
            }
            .store(in: &cancellables)
            
        $brightness
            .debounce(for: .milliseconds(50), scheduler: RunLoop.main)
            .sink { [weak self] newBrightness in
                guard self?.selectedMode == .constant else { return }
                self?.updateFlashlightState()
            }
            .store(in: &cancellables)
            
        $strobeFrequency
            .debounce(for: .milliseconds(50), scheduler: RunLoop.main)
            .sink { [weak self] newFrequency in
                guard self?.selectedMode == .strobe else { return }
                self?.updateFlashlightState()
            }
            .store(in: &cancellables)
    }
    
    func toggleFlashlight() {
        isFlashlightOn.toggle()
        hapticManager.impact(style: isFlashlightOn ? .heavy : .light)
    }
    
    func selectMode(_ mode: FlashlightMode) {
        if selectedMode != mode {
            selectedMode = mode
            hapticManager.impact(style: .light)
        }
    }
    
    private func updateFlashlightState() {
        guard isFlashlightOn else {
            flashlightManager.turnOff()
            return
        }
        
        switch selectedMode {
        case .constant:
            flashlightManager.setBrightness(level: brightness)
        case .pulse:
            flashlightManager.startPulse()
        case .sos:
            flashlightManager.startMorseCode(for: "SOS")
        case .strobe:
            flashlightManager.startStrobe(frequency: strobeFrequency)
        }
    }
    
    func handleTimerTap(durationInMinutes: Int) {
        if activeTimerDuration == durationInMinutes {
            stopTimer()
        } else {
            startTimer(durationInMinutes: durationInMinutes)
        }
        hapticManager.impact(style: .light)
    }
    
    private func startTimer(durationInMinutes: Int) {
        stopTimer()
        
        activeTimerDuration = durationInMinutes
        timeRemaining = durationInMinutes * 60
        
        activeTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.isFlashlightOn = false
            }
        }
    }
    
    private func stopTimer() {
        activeTimer?.invalidate()
        activeTimer = nil
        timeRemaining = 0
        activeTimerDuration = nil
    }
}
