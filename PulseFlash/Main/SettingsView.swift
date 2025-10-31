// Features/Settings/SettingsView.swift

import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()

    var body: some View {
        NavigationView {
            ZStack {
                Color.darkBackground.ignoresSafeArea()
                
                Form {
                    Section(header: Text("General").foregroundColor(.gray)) {
                        Toggle("Haptic Feedback", isOn: $viewModel.hapticsEnabled)
                            .onChange(of: viewModel.hapticsEnabled) { _ in
                                viewModel.toggleHaptics()
                            }
                    }
                    
                    Section(header: Text("Flashlight Settings").foregroundColor(.gray)) {
                        VStack(alignment: .leading) {
                            Text("Default Brightness: \(Int(viewModel.defaultBrightness * 100))%")
                            Slider(value: $viewModel.defaultBrightness, in: 0.1...1.0, step: 0.1)
                                .accentColor(.primaryYellow)
                                .onChange(of: viewModel.defaultBrightness) { newValue in
                                    viewModel.updateBrightness(newValue)
                                }
                        }
                        .padding(.vertical, 5)
                    }
                    
                    Section(header: Text("Quick Timers (in minutes)").foregroundColor(.gray)) {
                        ForEach(0..<viewModel.timerDurations.count, id: \.self) { index in
                            Stepper(value: Binding(
                                get: { viewModel.timerDurations[index] },
                                set: { newValue in
                                    viewModel.updateTimer(at: index, with: newValue)
                                }
                            ), in: 1...60) {
                                Text("Timer \(index + 1): \(viewModel.timerDurations[index]) min")
                            }
                        }
                    }
                    
                    Section(header: Text("About").foregroundColor(.gray)) {
                        HStack { Text("App Version"); Spacer(); Text("1.0.0").foregroundColor(.gray) }
                    }
                }
                .scrollContentBackground(.hidden)
            }
            .navigationTitle("Settings")
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
