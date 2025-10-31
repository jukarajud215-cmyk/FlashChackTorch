// Services/AudioAnalyzer.swift

import Foundation
import AVFoundation

class AudioAnalyzer: ObservableObject {
    
    @Published var soundLevel: Float = 0.0
    
    private var engine: AVAudioEngine?
    private var inputNode: AVAudioInputNode?
    
    var isAnalyzing: Bool {
        return engine?.isRunning ?? false
    }

    func start() {
        guard engine == nil || !engine!.isRunning else {
            print("Audio engine is already running.")
            return
        }
        
        AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
            guard let self = self else { return }
            
            guard granted else {
                print("Microphone permission denied.")
                return
            }
            
            DispatchQueue.main.async {
                self.setupEngine()
                self.startEngine()
            }
        }
    }
    
    private func setupEngine() {
        engine = AVAudioEngine()
        inputNode = engine?.inputNode
        
        let format = inputNode?.outputFormat(forBus: 0)
        
        inputNode?.installTap(onBus: 0, bufferSize: 1024, format: format) { [weak self] buffer, _ in
            guard let self = self else { return }
            
            let rms = self.calculateRMS(from: buffer)
            
            DispatchQueue.main.async {
                self.soundLevel = rms
            }
        }
    }
    
    private func startEngine() {
        do {
            try engine?.start()
        } catch {
            print("Could not start audio engine: \(error)")
        }
    }

    func stop() {
        engine?.stop()
        inputNode?.removeTap(onBus: 0)
        engine = nil
        inputNode = nil
        
        DispatchQueue.main.async {
            self.soundLevel = 0.0
        }
    }
    
    // Функция для вычисления Root Mean Square
    private func calculateRMS(from buffer: AVAudioPCMBuffer) -> Float {
        guard let channelData = buffer.floatChannelData?[0] else { return 0 }
        
        let frameLength = Int(buffer.frameLength)
        
        // Сумма квадратов (ИСПРАВЛЕННАЯ СТРОКА)
        let sumOfSquares = (0..<frameLength).reduce(0.0 as Float) { sum, i in
            let sample = channelData[i]
            return sum + (sample * sample)
        }
        
        // Среднее значение квадратов
        let meanSquare = sumOfSquares / Float(frameLength)
        
        // Корень из среднего значения (RMS)
        let rootMeanSquare = sqrt(meanSquare)
        
        return rootMeanSquare
    }
}
