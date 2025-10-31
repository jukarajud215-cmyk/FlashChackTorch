// Features/Onboarding/OnboardingModels.swift

import Foundation

struct OnboardingPage: Identifiable {
    let id = UUID()
    let imageName: String
    let title: String
    let description: String
}

// Данные для наших четырех экранов
extension OnboardingPage {
    static let data: [OnboardingPage] = [
        OnboardingPage(
            imageName: "bolt.heart.fill",
            title: "Power and Precision",
            description: "Go beyond a simple toggle. Adjust brightness, switch modes like Strobe & SOS, and set timers instantly."
        ),
        OnboardingPage(
            imageName: "music.note.tv.fill",
            title: "Sync with Your World",
            description: "Turn any sound into a light show. The flashlight pulses to the beat of your music, creating an instant party."
        ),
        OnboardingPage(
            imageName: "paintbrush.pointed.fill",
            title: "Create Your Atmosphere",
            description: "Use your screen as a colorful lamp. Choose from animated presets like 'Fireplace' and 'Rainbow' to set the mood."
        ),
        OnboardingPage(
            imageName: "hand.raised.fill",
            title: "Ready to Illuminate?",
            description: "To unlock all features, FlashChack Torch will ask for Microphone permission. Your data is never shared."
        )
    ]
}

// Features/Onboarding/OnboardingView.swift

import SwiftUI

struct OnboardingView: View {
    let onComplete: () -> Void
    
    @State private var currentPageIndex = 0
    private let pages = OnboardingPage.data
    
    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()
            
            VStack {
                // 1. Свайпаемая часть
                TabView(selection: $currentPageIndex) {
                    ForEach(pages.indices, id: \.self) { index in
                        OnboardingPageView(page: pages[index]).tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle())
                .animation(.easeInOut, value: currentPageIndex)
                
                // 2. Нижняя панель с кнопками
                bottomControls
                    .padding(.bottom, 40)
                    .padding(.horizontal)
            }
        }
    }
    
    @ViewBuilder
    private var bottomControls: some View {
        let isLastPage = currentPageIndex == pages.count - 1
        
        HStack {
            if isLastPage {
                Button(action: {
                    HapticManager.shared.notification(type: .success)
                    onComplete()
                }) {
                    Text("Get Started")
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(.darkBackground)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.primaryYellow)
                        .cornerRadius(15)
                }
            } else {
                Button("Skip") {
                    HapticManager.shared.impact(style: .light)
                    onComplete()
                }
                .foregroundColor(.secondaryAccent)
                
                Spacer()
                
                
                Spacer()
                
                Button("Next") {
                    HapticManager.shared.impact(style: .light)
                    currentPageIndex += 1
                }
                .foregroundColor(.primaryYellow)
            }
        }
    }
}

// Вспомогательное View для одной страницы онбординга
struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 30) {
            Image(systemName: page.imageName)
                .font(.system(size: 100))
                .foregroundColor(.primaryYellow)
                .padding(.bottom, 20)
            
            Text(page.title)
                .font(.largeTitle.bold())
                .foregroundColor(.lightText)
                .multilineTextAlignment(.center)
            
            Text(page.description)
                .font(.body)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, 40)
    }
}

// Вспомогательное View для индикатора страниц (точки)
struct PageIndicator: View {
    let pageCount: Int
    @Binding var currentPage: Int
    
    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<pageCount, id: \.self) { index in
                Circle()
                    .frame(width: 8, height: 8)
                    .foregroundColor(index == currentPage ? .primaryYellow : .secondaryAccent)
            }
        }
    }
}


struct OnboardingView_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingView(onComplete: {})
    }
}
