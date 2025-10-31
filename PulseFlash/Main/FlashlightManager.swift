// Services/FlashlightManager.swift

import Foundation
import AVFoundation

class FlashlightManager {
    
    static let shared = FlashlightManager()
    
    private var device: AVCaptureDevice? = AVCaptureDevice.default(for: .video)
    private var blinkingTask: Task<Void, Never>?

    private init() {}
    
    var isOn: Bool {
        guard let device = device else { return false }
        return device.torchMode == .on
    }

    private func setTorch(level: Float) {
        guard let device = device, device.hasTorch else { return }
        
        let clampedLevel = max(0.0, min(1.0, level))
        
        do {
            try device.lockForConfiguration()
            
            if clampedLevel > 0 {
                try device.setTorchModeOn(level: clampedLevel)
            } else {
                device.torchMode = .off
            }
            
            device.unlockForConfiguration()
        } catch {
            print("Error setting torch: \(error)")
        }
    }
    
    func turnOff() {
        stopBlinking()
        setTorch(level: 0)
    }
    
    func setBrightness(level: Float) {
        // ЯВНО ОСТАНАВЛИВАЕМ МИГАНИЕ ПЕРЕД УСТАНОВКОЙ ЯРКОСТИ
        stopBlinking()
        setTorch(level: level)
    }
    
    func startStrobe(frequency: Double) {
        stopBlinking()
        blinkingTask = Task {
            guard frequency > 0 else {
                turnOff()
                return
            }
            let delay = 1.0 / (frequency * 2)
            while !Task.isCancelled {
                setTorch(level: 1.0)
                try? await Task.sleep(for: .seconds(delay))
                setTorch(level: 0)
                try? await Task.sleep(for: .seconds(delay))
            }
        }
    }

    func startPulse() {
        stopBlinking()
        blinkingTask = Task {
            let maxBrightness: Float = 1.0
            let minBrightness: Float = 0.1
            var currentBrightness: Float = minBrightness
            var isIncreasing = true
            
            while !Task.isCancelled {
                if isIncreasing {
                    currentBrightness += 0.05
                    if currentBrightness >= maxBrightness {
                        isIncreasing = false
                    }
                } else {
                    currentBrightness -= 0.05
                    if currentBrightness <= minBrightness {
                        isIncreasing = true
                    }
                }
                setTorch(level: currentBrightness)
                try? await Task.sleep(for: .milliseconds(50))
            }
        }
    }
    
    func startMorseCode(for text: String) {
        stopBlinking()
        blinkingTask = Task {
            let morseCodeDictionary: [Character: String] = [
                "A": ".-", "B": "-...", "C": "-.-.", "D": "-..", "E": ".", "F": "..-.", "G": "--.",
                "H": "....", "I": "..", "J": ".---", "K": "-.-", "L": ".-..", "M": "--", "N": "-.",
                "O": "---", "P": ".--.", "Q": "--.-", "R": ".-.", "S": "...", "T": "-", "U": "..-",
                "V": "...-", "W": ".--", "X": "-..-", "Y": "-.--", "Z": "--..",
                "1": ".----", "2": "..---", "3": "...--", "4": "....-", "5": ".....",
                "6": "-....", "7": "--...", "8": "---..", "9": "----.", "0": "-----",
                " ": "/"
            ]
            
            let baseDuration = 0.2
            
            for char in text.uppercased() {
                guard !Task.isCancelled else { break }
                
                if let morseString = morseCodeDictionary[char] {
                    for morseChar in morseString {
                        guard !Task.isCancelled else { break }
                        
                        switch morseChar {
                        case ".":
                            setTorch(level: 1.0)
                            try? await Task.sleep(for: .seconds(baseDuration))
                        case "-":
                            setTorch(level: 1.0)
                            try? await Task.sleep(for: .seconds(baseDuration * 3))
                        case "/":
                             try? await Task.sleep(for: .seconds(baseDuration * 7))
                        default:
                            break
                        }
                        
                        setTorch(level: 0)
                        try? await Task.sleep(for: .seconds(baseDuration))
                    }
                    try? await Task.sleep(for: .seconds(baseDuration * 3))
                }
            }
            // Выключаем свет после завершения передачи, если задача не была отменена
            if !Task.isCancelled {
                setTorch(level: 0)
            }
        }
    }
    
    private func stopBlinking() {
        blinkingTask?.cancel()
        blinkingTask = nil
    }
}
