import SwiftUI
import CoreLocation
import WeatherKit

import UIKit

@main
struct MoodApp: App {
    @StateObject private var userViewModel = UserViewModel()
    @State private var isAppReady = false
    
    @State private var locationManager = CLLocationManager()
    
    init() {
        UserDefaults.standard.set(false, forKey: "AutoFillDisabled")
        
        let appearance = UINavigationBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.titleTextAttributes = [.foregroundColor: UIColor.black]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.black]
        
        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        
        UITabBar.appearance().backgroundColor = UIColor.systemBackground
        
        let captionFont = UIFont.preferredFont(forTextStyle: .caption2)
        UITabBarItem.appearance().setTitleTextAttributes([.font: UIFontMetrics(forTextStyle: .caption2).scaledFont(for: captionFont)], for: .normal)
        UITabBarItem.appearance().setTitleTextAttributes([.font: UIFontMetrics(forTextStyle: .caption2).scaledFont(for: captionFont)], for: .selected)
        
        UITabBar.appearance().itemSpacing = 1
        UITabBar.appearance().itemWidth = 60   
        
        UITabBar.appearance().itemPositioning = .centered
        
        UISegmentedControl.appearance().selectedSegmentTintColor = UIColor(AppColors.deepPink)
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor.white], for: .selected)
        UISegmentedControl.appearance().setTitleTextAttributes([.foregroundColor: UIColor(AppColors.deepPink)], for: .normal)
    }
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                if isAppReady {
                    ContentView()
                        .environmentObject(userViewModel)
                        .onAppear {
                            requestLocationPermission()
                            preloadWeatherKit()
                        }
                } else {
                    SplashScreen()
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                                isAppReady = true
                            }
                        }
                }
            }
        }
    }
    
    private func requestLocationPermission() {
        locationManager.requestWhenInUseAuthorization()
    }
    
    private func preloadWeatherKit() {
        Task {
            do {
                print("WeatherKit 서비스 초기화 중...")
                
                if let location = locationManager.location {
                    let service = WeatherKit.WeatherService.shared
                    do {
                        let _ = try await service.weather(for: location, including: .current)
                        print("WeatherKit 서비스 초기화 성공")
                    } catch {
                        print("WeatherKit 초기화 오류: \(error.localizedDescription)")
                        
                        if let nsError = error as NSError? {
                            print("오류 도메인: \(nsError.domain)")
                            print("오류 코드: \(nsError.code)")
                            print("오류 사용자 정보: \(nsError.userInfo)")
                            
                            if nsError.domain == "WeatherKitError" {
                                print("WeatherKit 권한 문제일 수 있습니다. 개발자 계정과 앱 설정을 확인하세요.")
                            }
                        }
                    }
                } else {
                    print("현재 위치를 가져올 수 없어 WeatherKit 초기화를 건너뜁니다.")
                }
            }
        }
    }
} 
