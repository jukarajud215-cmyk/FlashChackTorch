// Features/ScreenLight/AtmosphereView.swift

import SwiftUI

struct AtmosphereView: View {
    let atmosphere: Atmosphere
    
    // Состояния для анимаций, специфичных для этого View
    @State private var animatedColor: Color
    @Binding var rainbowColor: Color
    
    let dismissAction: () -> Void
    
    init(atmosphere: Atmosphere, rainbowColor: Binding<Color>, dismissAction: @escaping () -> Void) {
        self.atmosphere = atmosphere
        self._animatedColor = State(initialValue: atmosphere.startColor)
        self._rainbowColor = rainbowColor
        self.dismissAction = dismissAction
    }
    
    var body: some View {
        ZStack {
            backgroundColor
                .ignoresSafeArea()
                .animation(.easeInOut(duration: 0.5), value: animatedColor)
            
            // Скрытая кнопка для выхода по тапу
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture(perform: dismissAction)
        }
        .onAppear(perform: startAnimation)
    }
    
    @ViewBuilder
    private var backgroundColor: some View {
        switch atmosphere.name {
        case "Rainbow":
            rainbowColor.animation(.linear, value: rainbowColor)
        case "Fireplace":
            animatedColor
        case "Police":
            animatedColor
        default:
            animatedColor
        }
    }
    
    private func startAnimation() {
        switch atmosphere.name {
        case "Fireplace":
            Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                let randomBrightness = Double.random(in: 0.7...1.0)
                let randomRed = Double.random(in: 0.8...1.0)
                self.animatedColor = Color(red: randomRed, green: 0.4, blue: 0.0).opacity(randomBrightness)
            }
        case "Police":
            Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { _ in
                self.animatedColor = (self.animatedColor == .red) ? .blue : .red
            }
        default:
            break
        }
    }
}
