// Features/ScreenLight/ScreenLightViewModel.swift

import Foundation
import SwiftUI
import Combine

class ScreenLightViewModel: ObservableObject {
    
    @Published var selectedMode: ScreenMode = .singleColor
    @Published var selectedColor: Color = .red
    @Published var activeAtmosphere: Atmosphere? = nil
    
    @Published var atmospheres: [Atmosphere] = [
        .init(name: "Rainbow", iconName: "rainbow", startColor: .red),
        .init(name: "Fireplace", iconName: "flame.fill", startColor: .orange),
        .init(name: "Police", iconName: "exclamationmark.triangle.fill", startColor: .blue)
    ]
    
    // Для анимации радуги
    @Published var rainbowColor: Color = .red
    private var rainbowTimer: AnyCancellable?
    private var rainbowHue: Double = 0.0

    func selectAtmosphere(_ atmosphere: Atmosphere) {
        self.activeAtmosphere = atmosphere
        if atmosphere.name == "Rainbow" {
            startRainbowAnimation()
        }
    }
    
    func dismissAtmosphere() {
        self.activeAtmosphere = nil
        stopRainbowAnimation()
    }
    
    private func startRainbowAnimation() {
        rainbowHue = 0.0
        rainbowTimer = Timer.publish(every: 0.02, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.rainbowHue += 0.002
                if self.rainbowHue > 1.0 { self.rainbowHue = 0.0 }
                self.rainbowColor = Color(hue: self.rainbowHue, saturation: 1.0, brightness: 1.0)
            }
    }
    
    private func stopRainbowAnimation() {
        rainbowTimer?.cancel()
        rainbowTimer = nil
    }
}
