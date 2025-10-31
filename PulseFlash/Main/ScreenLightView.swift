// Features/ScreenLight/ScreenLightView.swift

import SwiftUI

struct ScreenLightView: View {
    @StateObject private var viewModel = ScreenLightViewModel()

    private let columns: [GridItem] = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                // Фон меняется в зависимости от режима
                (viewModel.selectedMode == .singleColor ? viewModel.selectedColor : Color.darkBackground)
                    .ignoresSafeArea()
                    .animation(.easeInOut, value: viewModel.selectedColor)
                    .animation(.easeInOut, value: viewModel.selectedMode)
                
                VStack {
                    Picker("Screen Mode", selection: $viewModel.selectedMode.animation()) {
                        ForEach(ScreenMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding()
                    
                    if viewModel.selectedMode == .singleColor {
                        ColorPicker("Select a color", selection: $viewModel.selectedColor, supportsOpacity: false)
                            .padding()
                            .colorScheme(.dark) // Чтобы текст на ColorPicker был белым
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 16) {
                                ForEach(viewModel.atmospheres) { atmosphere in
                                    AtmosphereCellView(atmosphere: atmosphere) {
                                        viewModel.selectAtmosphere(atmosphere)
                                    }
                                }
                            }
                            .padding()
                        }
                    }
                    
                    Spacer()
                }
            }
            .fullScreenCover(item: $viewModel.activeAtmosphere) { atmosphere in
                AtmosphereView(
                    atmosphere: atmosphere,
                    rainbowColor: $viewModel.rainbowColor,
                    dismissAction: {
                        viewModel.dismissAtmosphere()
                    }
                )
            }
            .navigationTitle("Screen Light")
        }
    }
}

// Вспомогательное View для ячейки в сетке
struct AtmosphereCellView: View {
    let atmosphere: Atmosphere
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 12) {
                Image(systemName: atmosphere.iconName)
                    .font(.largeTitle)
                    .foregroundColor(atmosphere.startColor)
                
                Text(atmosphere.name)
                    .font(.headline)
                    .foregroundColor(.lightText)
            }
            .frame(maxWidth: .infinity, minHeight: 150)
            .background(Color.secondaryAccent.opacity(0.5))
            .cornerRadius(20)
        }
    }
}

struct ScreenLightView_Previews: PreviewProvider {
    static var previews: some View {
        ScreenLightView()
    }
}
