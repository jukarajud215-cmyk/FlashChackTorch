// Features/Main/MainView.swift

import SwiftUI

struct MainView: View {
    init() {
        UITabBar.appearance().backgroundColor = UIColor(Color.darkBackground.opacity(0.8))
        UITabBar.appearance().unselectedItemTintColor = UIColor(Color.secondaryAccent)
    }
    
    var body: some View {
        TabView {
            FlashlightView()
                .tabItem {
                    Image(systemName: "flashlight.on.fill")
                    Text("Flashlight")
                }
            
            ModesView()
                .tabItem {
                    Image(systemName: "slider.horizontal.3")
                    Text("Modes")
                }
            
            ScreenLightView()
                .tabItem {
                    Image(systemName: "display")
                    Text("Screen Light")
                }
            
            SettingsView()
                .tabItem {
                    Image(systemName: "gear")
                    Text("Settings")
                }
        }
        .accentColor(.primaryYellow)
    }
}

struct MainView_Previews: PreviewProvider {
    static var previews: some View {
        MainView()
    }
}
