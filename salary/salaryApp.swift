import SwiftUI
import TipKit


@main
struct salaryApp: App {
    @AppStorage("hasShownOnboarding") var hasShownOnboarding = false
    @State private var showSecondOnboarding = false
    @State private var settings = CalcSettings()
    
    var body: some Scene {
        
        let displayFirstSheetBinding = Binding<Bool>(
            get: {
                if hasShownOnboarding {
                    return false
                }  else {
                    return true
                }
            },
            set: { newValue in 
                if newValue {
                    hasShownOnboarding = false
                }
                else
                    {
                    hasShownOnboarding = true
                }
            }
        )
        
        WindowGroup {            
            NewContentView(settings: settings)
                .task {
                    //Tips.hideAllTipsForTesting()
                 
                    try? Tips.configure([
                        .displayFrequency(.immediate),
                        .datastoreLocation(.applicationDefault)
                    ])
                }
                .sheet(isPresented: displayFirstSheetBinding) {
                            OnboardingView(model: OnboardingViewModel(type: .start), dismissal: displayFirstSheetBinding)
                        .onDisappear {
                            showSecondOnboarding = true
                            hasShownOnboarding = true
                        }
                }
                .sheet(isPresented: $showSecondOnboarding) {
                    OnboardingView(model: OnboardingViewModel(type: .features), dismissal: $showSecondOnboarding)
                        .onDisappear {
                            hasShownOnboarding = true
                            showSecondOnboarding = false
                        }
                }
        }
    }
}
