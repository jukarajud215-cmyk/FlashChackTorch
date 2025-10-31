// Features/Modes/MusicSync/MusicSyncView.swift

import SwiftUI

struct MusicSyncView: View {
    @StateObject private var viewModel = MusicSyncViewModel()
    
    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()
            
            VStack(spacing: 40) {
                Text("Music Sync")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.lightText)

                SoundVisualizer(soundLevel: viewModel.currentSoundLevel)
                
                VStack {
                    Text("Sensitivity: \(Int(viewModel.sensitivity * 1000))")
                        .font(.caption)
                        .foregroundColor(.lightText)
                    Slider(value: $viewModel.sensitivity, in: 0.01...0.5)
                        .accentColor(.primaryYellow)
                }
                .padding(.horizontal, 40)
                
                Button(action: {
                    viewModel.toggleListening()
                }) {
                    Text(viewModel.isListening ? "STOP" : "START LISTENING")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(viewModel.isListening ? .white : .darkBackground)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(viewModel.isListening ? Color.red : Color.primaryYellow)
                        .cornerRadius(15)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding(.top, 50)
        }
        .onDisappear {
            viewModel.cleanup()
        }
    }
}

// Вспомогательное View для визуализатора
struct SoundVisualizer: View {
    var soundLevel: Float
    
    // Ограничиваем масштаб, чтобы не было слишком резких скачков
    private var scale: CGFloat {
        let normalized = min(CGFloat(soundLevel * 10), 1.0)
        return 1.0 + normalized * 0.8
    }
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.primaryYellow.opacity(0.3), lineWidth: 10)
            
            Circle()
                .trim(from: 0, to: CGFloat(soundLevel * 10))
                .stroke(Color.primaryYellow, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                .rotationEffect(.degrees(-90))
        }
        .frame(width: 200, height: 200)
        .scaleEffect(scale)
        .animation(.spring(response: 0.2, dampingFraction: 0.5), value: scale)
    }
}


struct MusicSyncView_Previews: PreviewProvider {
    static var previews: some View {
        MusicSyncView()
    }
}
