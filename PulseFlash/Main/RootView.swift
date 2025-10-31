// Features/Root/RootView.swift

import SwiftUI

struct RootView: View {
    // Эта переменная автоматически читает и записывает значение в UserDefaults.
    // Если значения нет, по умолчанию будет false.
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding: Bool = false
    
    var body: some View {
        if hasCompletedOnboarding {
            // Если онбординг пройден, показываем главный экран
            MainView()
        } else {
            // Иначе, показываем онбординг
            OnboardingView(onComplete: {
                // Это замыкание выполнится, когда пользователь нажмет "Get Started"
                hasCompletedOnboarding = true
            })
        }
    }
}

struct RootView_Previews: PreviewProvider {
    static var previews: some View {
        RootView()
    }
}
