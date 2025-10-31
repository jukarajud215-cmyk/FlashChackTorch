// Features/Modes/MorseCode/MorseCodeView.swift

import SwiftUI

struct MorseCodeView: View {
    @StateObject private var viewModel = MorseCodeViewModel()
    @FocusState private var isTextFieldFocused: Bool

    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Morse Code Transmitter")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.lightText)
                
                TextField("Enter your message", text: $viewModel.inputText)
                    .textFieldStyle(.roundedBorder)
                    .padding(.horizontal)
                    .focused($isTextFieldFocused)
                    .disabled(viewModel.isTransmitting)

                if viewModel.isTransmitting {
                    Button(action: {
                        viewModel.stopTransmission()
                    }) {
                        Text("STOP")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(15)
                    }
                    .padding(.horizontal)
                } else {
                    Button(action: {
                        isTextFieldFocused = false // Скрыть клавиатуру
                        viewModel.startTransmission()
                    }) {
                        Text("TRANSMIT")
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.darkBackground)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(viewModel.inputText.isEmpty ? Color.secondaryAccent : Color.primaryYellow)
                            .cornerRadius(15)
                    }
                    .disabled(viewModel.inputText.isEmpty)
                    .padding(.horizontal)
                }

                Spacer()
            }
            .padding(.top, 50)
        }
        .onDisappear {
            // Убедимся, что фонарик выключится при уходе с экрана
            viewModel.stopTransmission()
        }
    }
}

struct MorseCodeView_Previews: PreviewProvider {
    static var previews: some View {
        MorseCodeView()
    }
}
