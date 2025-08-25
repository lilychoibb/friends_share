import SwiftUI
import UIKit

struct ProfileView: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @StateObject private var moodViewModel = MoodViewModel()
    @State private var showAuthView = false
    @State private var showDeleteAccountModal = false
    @State private var password = ""
    @State private var isDeleteLoading = false
    @State private var deleteErrorMessage: String? = nil
    
    var body: some View {
        Group {
            if userViewModel.isLoggedIn {
                GeometryReader { geo in
                    ScrollView(.vertical, showsIndicators: true) {
                        VStack(spacing: 24) {
                            VStack(spacing: 12) {
                                Spacer()
                                    .frame(height: 10)
                                
                                Image(systemName: "person.circle.fill")
                                    .resizable()
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 80, height: 80)
                                    .foregroundColor(AppColors.deepPink)
                                
                                if let user = userViewModel.currentUser {
                                    Text(user.username)
                                        .font(.title3)
                                        .fontWeight(.bold)
                                    
                                    Text(user.email)
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                    
                                    Text("가입일: \(formattedDate(user.createdAt))")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                                
                                Spacer()
                                    .frame(height: 5)
                            }
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color(.systemGray6))
                            .cornerRadius(12)
                            .padding(.horizontal)
                            
                            if let userId = userViewModel.currentUser?.id {
                                let moods = moodViewModel.userMoods.filter { $0.userId == userId }
                                
                                UserStatsCard(moods: moods)
                                    .padding(.horizontal)
                            }
                            
                            SettingsSection(showDeleteAccountModal: $showDeleteAccountModal)
                                .padding(.horizontal)
                            
                            Button(action: {
                                userViewModel.signOut()
                            }) {
                                Text("로그아웃")
                                    .fontWeight(.medium)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(AppColors.deepPink)
                                    .cornerRadius(8)
                            }
                            .padding(.horizontal)
                        }
                        .padding(.bottom, 20)
                        .frame(minHeight: geo.size.height)
                    }
                }
                .sheet(isPresented: $showDeleteAccountModal) {
                    DeleteAccountModal(
                        isPresented: $showDeleteAccountModal,
                        password: $password,
                        isLoading: $isDeleteLoading,
                        errorMessage: $deleteErrorMessage,
                        onDelete: deleteAccount
                    )
                }
            } else {
                LoginRequiredView(
                    showAuthView: $showAuthView,
                    iconName: "person.crop.circle.badge.questionmark",
                    title: "프로필을 보려면 로그인이 필요합니다",
                    description: "로그인하여 개인 정보를 관리하고 감정 기록을 확인해보세요"
                )
            }
        }
        .navigationBarTitle("내 프로필", displayMode: .inline)
        
        NavigationLink(destination: AuthView(), isActive: $showAuthView) {
            EmptyView()
        }
        .onChange(of: showAuthView) { newValue in
            if !newValue {
                showAuthView = false
            }
        }
        .onAppear {
            if let userId = userViewModel.currentUser?.id {
                Task {
                    await moodViewModel.loadUserMoods(userId: userId)
                }
            }
        }
    }
    
    private func deleteAccount() {
        isDeleteLoading = true
        userViewModel.deleteAccount(password: password) { success, errorMessage in
            isDeleteLoading = false
            if success {
                showDeleteAccountModal = false
                password = ""
            } else {
                deleteErrorMessage = errorMessage
            }
        }
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .none
        return formatter.string(from: date)
    }
}

struct SettingsSection: View {
    @Binding var showDeleteAccountModal: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("설정")
                .font(.headline)
                .padding(.bottom, 4)
            
            VStack(spacing: 0) {
                Button(action: {
                    if let url = URL(string: "https://suave-bearskin-3ab.notion.site/Privacy-Policy-for-1bbfc05c227a80acbcb0e3c8cf6f9a0e?pvs=4") {
                        UIApplication.shared.open(url)
                    }
                }) {
                    HStack {
                        Image(systemName: "lock.shield")
                            .frame(width: 24, height: 24)
                            .foregroundColor(AppColors.vividPink)
                        
                        Text("개인정보 처리방침")
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal)
                    .background(Color(.systemBackground))
                }
                
                Divider()
                    .padding(.leading)
                
                Button(action: {
                    showDeleteAccountModal = true
                }) {
                    HStack {
                        Image(systemName: "trash")
                            .frame(width: 24, height: 24)
                            .foregroundColor(.red)
                        
                        Text("계정 삭제")
                            .foregroundColor(.red)
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                    }
                    .padding(.vertical, 12)
                    .padding(.horizontal)
                    .background(Color(.systemBackground))
                }
            }
            .background(Color(.systemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color(.systemGray4), lineWidth: 0.5)
            )
        }
    }
}

struct DeleteAccountModal: View {
    @Binding var isPresented: Bool
    @Binding var password: String
    @Binding var isLoading: Bool
    @Binding var errorMessage: String?
    var onDelete: () -> Void
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 60, height: 60)
                    .foregroundColor(AppColors.vividPink)
                    .padding(.top, 20)
                
                Text("계정 삭제")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(AppColors.deepPink)
                
                VStack(spacing: 10) {
                    Text("정말로 계정을 삭제하시겠습니까?")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                    
                    Text("계정을 삭제하면 모든 데이터가 영구적으로 삭제되며 이 작업은 되돌릴 수 없습니다.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding(.vertical)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("계정 비밀번호 확인")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    NoSuggestionSecureField(text: $password, placeholder: "비밀번호")
                        .padding()
                        .background(AppColors.primaryPink.opacity(0.2))
                        .cornerRadius(8)
                        .frame(height: 50)
                }
                .padding(.horizontal)
                
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(AppColors.deepPink)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                
                HStack(spacing: 12) {
                    Button(action: {
                        isPresented = false
                        password = ""
                        errorMessage = nil
                    }) {
                        Text("취소")
                            .fontWeight(.medium)
                            .foregroundColor(AppColors.deepPink)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(AppColors.primaryPink.opacity(0.2))
                            .cornerRadius(8)
                    }
                    
                    Button(action: onDelete) {
                        if isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(AppColors.vividPink)
                                .cornerRadius(8)
                        } else {
                            Text("삭제")
                                .fontWeight(.medium)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(AppColors.vividPink)
                                .cornerRadius(8)
                        }
                    }
                    .disabled(password.isEmpty || isLoading)
                    .opacity(password.isEmpty ? 0.6 : 1.0)
                }
                .padding(.horizontal)
                
                Spacer()
            }
            .padding()
            .background(Color(.systemBackground))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(AppColors.secondaryPink, lineWidth: 1)
                    .opacity(0.3)
            )
            .navigationBarTitle("", displayMode: .inline)
            .navigationBarItems(trailing: Button(action: {
                isPresented = false
                password = ""
                errorMessage = nil
            }) {
                Image(systemName: "xmark")
                    .foregroundColor(AppColors.deepPink)
            })
        }
    }
}

struct UserStatsCard: View {
    let moods: [Mood]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("나의 통계")
                .font(.headline)
                .frame(maxWidth: .infinity, alignment: .center)
            
            VStack(spacing: 8) {
                HStack {
                    StatItem(
                        title: "기록 횟수",
                        value: "\(moods.count)회",
                        icon: "calendar",
                        color: .blue
                    )
                    
                    Divider()
                    
                    StatItem(
                        title: "가장 많은 감정",
                        value: mostFrequentMood,
                        icon: "heart.fill",
                        color: .pink
                    )
                }
                
                Divider()
                
                HStack {
                    StatItem(
                        title: "행복 비율",
                        value: "\(happinessPercentage)%",
                        icon: "face.smiling",
                        color: .green
                    )
                    
                    Divider()
                    
                    StatItem(
                        title: "기록 연속일",
                        value: "\(streakDays)일",
                        icon: "flame.fill",
                        color: .orange
                    )
                }
            }
        }
        .padding(8)
        .background(AppColors.primaryPink.opacity(0.3))
        .cornerRadius(12)
    }
    
    private var mostFrequentMood: String {
        let moodCounts = Dictionary(grouping: moods, by: { $0.type })
            .mapValues { $0.count }
        
        if let mostFrequent = moodCounts.max(by: { $0.value < $1.value }) {
            return mostFrequent.key.displayName
        }
        
        return "없음"
    }
    
    private var happinessPercentage: Int {
        guard !moods.isEmpty else { return 0 }
        
        let happyMoods = moods.filter { $0.type == .happy || $0.type == .veryHappy }
        return Int(Double(happyMoods.count) / Double(moods.count) * 100)
    }
    
    private var streakDays: Int {
        let calendar = Calendar.current
        
        let sortedDates = moods.map { $0.date }
            .sorted(by: >)
            .map { calendar.startOfDay(for: $0) }
        
        guard let mostRecent = sortedDates.first else { return 0 }
        
        var currentStreak = 1
        var currentDate = mostRecent
        
        let today = calendar.startOfDay(for: Date())
        if !calendar.isDate(currentDate, inSameDayAs: today) && 
           !calendar.isDateInYesterday(currentDate) {
            return 0
        }
        
        for i in 1..<sortedDates.count {
            let previousDate = calendar.date(byAdding: .day, value: -1, to: currentDate)!
            
            if calendar.isDate(sortedDates[i], inSameDayAs: previousDate) {
                currentStreak += 1
                currentDate = previousDate
            } else {
                break
            }
        }
        
        return currentStreak
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(getSofterColor())
                .frame(maxWidth: .infinity, alignment: .center)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .center)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
        .background(Color(.systemGray5))
        .cornerRadius(10)
    }
    
    private func getSofterColor() -> Color {
        switch icon {
        case "calendar":
            return AppColors.deepPink
        case "heart.fill":
            return AppColors.vividPink
        case "face.smiling":
            return AppColors.vividPink
        case "flame.fill":
            return AppColors.deepPink
        default:
            return AppColors.lightPurple
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationView {
                ProfileView()
                    .environmentObject(createMockUserViewModel(isLoggedIn: true))
                    .previewDisplayName("로그인 상태")
            }
            
            NavigationView {
                ProfileView()
                    .environmentObject(createMockUserViewModel(isLoggedIn: false))
                    .previewDisplayName("비로그인 상태")
            }
        }
    }
    
    static func createMockUserViewModel(isLoggedIn: Bool) -> UserViewModel {
        let viewModel = UserViewModel()
        if isLoggedIn {
            viewModel.currentUser = User(
                id: "preview-user-id",
                username: "테스트사용자",
                email: "test@example.com",
                createdAt: Date()
            )
        }
        return viewModel
    }
} 
