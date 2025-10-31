// Features/Modes/ModesView.swift

import SwiftUI

struct ModeItem: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let iconName: String
    let destination: AnyView
}

struct ModesView: View {
    @StateObject private var viewModel = ModesViewModel()
    
    let modeItems: [ModeItem] = [
        ModeItem(
            name: "Morse Code",
            description: "Transmit messages using light",
            iconName: "ellipsis.message.fill",
            destination: AnyView(MorseCodeView())
        ),
        // НОВЫЙ ЭЛЕМЕНТ
        ModeItem(
            name: "Music Sync",
            description: "Flash to the beat of any sound",
            iconName: "music.mic",
            destination: AnyView(MusicSyncView())
        )
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.darkBackground.ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        ForEach(modeItems) { item in
                            NavigationLink(destination: item.destination) {
                                ModeListItem(item: item)
                            }
                        }
                    }
                    .padding()
                }
                .navigationTitle(viewModel.title)
            }
            .navigationBarTitleDisplayMode(.large)
        }
        .navigationViewStyle(StackNavigationViewStyle())
    }
}

struct ModeListItem: View {
    let item: ModeItem
    
    var body: some View {
        HStack(spacing: 20) {
            Image(systemName: item.iconName)
                .font(.largeTitle)
                .foregroundColor(.primaryYellow)
                .frame(width: 60)
            
            VStack(alignment: .leading) {
                Text(item.name)
                    .font(.headline)
                    .foregroundColor(.lightText)
                Text(item.description)
                    .font(.subheadline)
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.leading)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.secondaryAccent)
        }
        .padding()
        .background(Color.secondaryAccent.opacity(0.3))
        .cornerRadius(15)
    }
}


struct ModesView_Previews: PreviewProvider {
    static var previews: some View {
        ModesView()
    }
}
