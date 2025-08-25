import SwiftUI
import UIKit

struct CustomTabView: View {
    @Binding var selectedTab: Int
    
    var body: some View {
        VStack(spacing: 0) {
            TabContent(selectedTab: selectedTab, tabSelection: $selectedTab)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .edgesIgnoringSafeArea(.bottom)
            
            HStack(spacing: 0) {
                ForEach(0..<4) { index in
                    Button(action: {
                        self.selectedTab = index
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: getIcon(for: index))
                                .font(.headline)
                            
                            Text(getTitle(for: index))
                                .font(.caption2)
                        }
                        .foregroundColor(selectedTab == index ? AppColors.deepPink : Color.gray)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                    }
                }
            }
            .background(Color(UIColor.systemBackground))
            .overlay(
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundColor(Color(UIColor.systemGray4)),
                alignment: .top
            )
        }
        .navigationBarTitle(getNavTitle(for: selectedTab), displayMode: .inline)
    }
    
    private func getIcon(for tab: Int) -> String {
        switch tab {
        case 0: return "house"
        case 1: return "heart.fill"
        case 2: return "chart.bar.fill"
        case 3: return "person.fill"
        default: return "house"
        }
    }
    
    private func getTitle(for tab: Int) -> String {
        switch tab {
        case 0: return "홈"
        case 1: return "기분 기록"
        case 2: return "감정 통계"
        case 3: return "내 정보"
        default: return "홈"
        }
    }
    
    private func getNavTitle(for tab: Int) -> String {
        switch tab {
        case 0: return "홈"
        case 1: return "기분 기록"
        case 2: return "감정 통계"
        case 3: return "내 정보"
        default: return "홈"
        }
    }
}

struct TabContent: View {
    let selectedTab: Int
    @Binding var tabSelection: Int
    @EnvironmentObject private var userViewModel: UserViewModel
    @StateObject private var moodViewModel = MoodViewModel()
    
    var body: some View {
        GeometryReader { geometry in
            Group {
                switch selectedTab {
                case 0:
                    HomeView()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .environmentObject(moodViewModel)
                case 1:
                    MoodRecordView(tabSelection: $tabSelection)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .environmentObject(moodViewModel)
                case 2:
                    EmotionDataView()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .environmentObject(moodViewModel)
                case 3:
                    ProfileView()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                default:
                    HomeView()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .environmentObject(moodViewModel)
                }
            }
        }
        .onChange(of: tabSelection) { newValue in
            if newValue == 0 {
                if let userId = userViewModel.currentUser?.id {
                    if !moodViewModel.isLoading {
                        Task {
                            await moodViewModel.loadUserMoods(userId: userId)
                            
                            await MainActor.run {
                                moodViewModel.needsHomeRefresh = false
                            }
                        }
                    }
                }
            }
        }
    }
} 
