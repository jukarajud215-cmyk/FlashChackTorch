// Features/Flashlight/FlashlightView.swift

import SwiftUI

struct FlashlightView: View {
    @StateObject private var viewModel = FlashlightViewModel()
    
    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()
            
            VStack(spacing: 40) {
                Spacer()
                
                powerButton
                
                if viewModel.isFlashlightOn {
                    controlPanel
                        .transition(.scale.combined(with: .opacity))
                } else {
                    controlPanel.hidden()
                }

                Spacer()
                Spacer()
            }
        }
        .animation(.easeInOut(duration: 0.3), value: viewModel.isFlashlightOn)
        .animation(.bouncy(duration: 0.4), value: viewModel.selectedMode)
    }
    
    private var powerButton: some View {
        Button(action: { viewModel.toggleFlashlight() }) {
            ZStack {
                Circle()
                    .foregroundColor(viewModel.isFlashlightOn ? .primaryYellow.opacity(0.5) : .secondaryAccent.opacity(0.5))
                    .frame(width: 200, height: 200)
                
                Circle()
                    .foregroundColor(viewModel.isFlashlightOn ? .primaryYellow : .secondaryAccent)
                    .frame(width: 180, height: 180)
                
                Image(systemName: "power")
                    .font(.system(size: 80, weight: .bold))
                    .foregroundColor(.darkBackground)
            }
        }
        .shadow(color: viewModel.isFlashlightOn ? .primaryYellow.opacity(0.7) : .clear, radius: 30, x: 0, y: 0)
    }
    
    private var controlPanel: some View {
        VStack(spacing: 30) {
            modesCarousel
            slider
            timers
        }
        .padding(.horizontal)
    }
    
    private var modesCarousel: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 20) {
                ForEach(FlashlightMode.allCases, id: \.self) { mode in
                    ModeButton(mode: mode, selectedMode: $viewModel.selectedMode)
                }
            }
            .padding(.horizontal)
        }
    }
    
    @ViewBuilder
    private var slider: some View {
        if viewModel.selectedMode == .strobe {
            VStack {
                Text("Frequency: \(String(format: "%.1f", viewModel.strobeFrequency)) Hz")
                    .font(.caption).foregroundColor(.lightText)
                Slider(value: $viewModel.strobeFrequency, in: 1.0...30.0, step: 0.5)
                    .accentColor(.primaryYellow)
            }
        } else if viewModel.selectedMode == .constant {
            VStack {
                Text("Brightness: \(Int(viewModel.brightness * 100))%")
                    .font(.caption).foregroundColor(.lightText)
                Slider(value: $viewModel.brightness, in: 0.01...1.0)
                    .accentColor(.primaryYellow)
            }
        } else {
            Slider(value: .constant(0.5)).accentColor(.primaryYellow).hidden().padding(.vertical, 10)
        }
    }
    
    private var timers: some View {
        HStack(spacing: 15) {
            ForEach(viewModel.timerDurations, id: \.self) { duration in
                TimerButton(
                    duration: duration,
                    isActive: viewModel.activeTimerDuration == duration,
                    action: {
                        viewModel.handleTimerTap(durationInMinutes: duration)
                    }
                )
            }
        }
    }
}

// TimerButton остается без изменений, но будет работать по-новому из-за новой логики isActive
struct TimerButton: View {
    let duration: Int
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text("\(duration) min")
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(isActive ? .darkBackground : .lightText)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(isActive ? Color.primaryYellow : Color.secondaryAccent)
                .cornerRadius(20)
                .animation(.easeInOut, value: isActive)
        }
    }
}

struct ModeButton: View {
    let mode: FlashlightMode
    @Binding var selectedMode: FlashlightMode
    
    private var isSelected: Bool {
        mode == selectedMode
    }
    
    var body: some View {
        Button(action: {
            selectedMode = mode
        }) {
            VStack {
                Image(systemName: iconName(for: mode))
                    .font(.system(size: 24))
                    .frame(width: 60, height: 60)
                    .background(isSelected ? Color.primaryYellow : Color.secondaryAccent)
                    .foregroundColor(isSelected ? .darkBackground : .lightText)
                    .clipShape(Circle())
                
                Text(name(for: mode))
                    .font(.caption)
                    .foregroundColor(isSelected ? .primaryYellow : .lightText)
            }
        }
    }
    
    private func iconName(for mode: FlashlightMode) -> String {
        switch mode {
        case .constant: return "line.diagonal"
        case .pulse: return "waveform.path.ecg"
        case .sos: return "lifepreserver.fill"
        case .strobe: return "bolt.fill"
        }
    }
    
    private func name(for mode: FlashlightMode) -> String {
        switch mode {
        case .constant: return "Steady"
        case .pulse: return "Pulse"
        case .sos: return "SOS"
        case .strobe: return "Strobe"
        }
    }
}

struct FlashlightView_Previews: PreviewProvider {
    static var previews: some View {
        FlashlightView()
    }
}
