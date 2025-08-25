import SwiftUI
import UIKit

struct MoodRecordView: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @StateObject private var moodViewModel = MoodViewModel()
    @Environment(\.presentationMode) var presentationMode
    @Binding var tabSelection: Int
    
    @State private var selectedMood: MoodType?
    @State private var note: String = ""
    @State private var selectedActivities: Set<String> = []
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    @State private var showAuthView = false
    @State private var showingSuccessModal = false
    
    init(tabSelection: Binding<Int>? = nil) {
        self._tabSelection = tabSelection ?? .constant(1)
    }
    
    let commonActivities = [
        "운동", "일", "휴식", "친구", "가족", 
        "여행", "독서", "영화", "음악", "공부",
        "취미", "게임", "쇼핑", "요리", "명상"
    ]
    
    var body: some View {
        Group {
            if userViewModel.isLoggedIn {
                GeometryReader { geo in
                    ScrollView(.vertical, showsIndicators: true) {
                        VStack(alignment: .leading, spacing: 24) {
                            Text("오늘 기분이 어떠세요?")
                                .font(.title)
                                .fontWeight(.bold)
                                .padding(.horizontal)
                            
                            if moodViewModel.todayMood != nil {
                                HStack {
                                    Image(systemName: "exclamationmark.circle.fill")
                                        .foregroundColor(.orange)
                                    Text("오늘은 이미 감정을 기록하셨습니다. 하루에 한 번만 기록할 수 있습니다.")
                                        .font(.subheadline)
                                        .foregroundColor(.orange)
                                }
                                .padding()
                                .background(Color.orange.opacity(0.1))
                                .cornerRadius(10)
                                .padding(.horizontal)
                            }
                            
                            if let errorMessage = moodViewModel.errorMessage, !moodViewModel.isMoodAlreadyExistsError {
                                HStack {
                                    Image(systemName: "exclamationmark.triangle.fill")
                                        .foregroundColor(.red)
                                    Text(errorMessage)
                                        .font(.subheadline)
                                        .foregroundColor(.red)
                                }
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(10)
                                .padding(.horizontal)
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("감정 선택")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                LazyVGrid(
                                    columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 5),
                                    spacing: 10
                                ) {
                                    ForEach(MoodType.allCases, id: \.self) { mood in
                                        MoodButton(
                                            mood: mood,
                                            isSelected: selectedMood == mood,
                                            action: {
                                                withAnimation {
                                                    selectedMood = mood
                                                }
                                            }
                                        )
                                    }
                                }
                                .padding(.horizontal)
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("메모")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                TextEditor(text: $note)
                                    .frame(height: 100)
                                    .padding(8)
                                    .background(Color(.systemGray6))
                                    .cornerRadius(8)
                                    .padding(.horizontal)
                            }
                            
                            VStack(alignment: .leading, spacing: 12) {
                                Text("활동")
                                    .font(.headline)
                                    .padding(.horizontal)
                                
                                LazyVGrid(
                                    columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3),
                                    spacing: 10
                                ) {
                                    ForEach(commonActivities, id: \.self) { activity in
                                        ActivityButton(
                                            title: activity,
                                            isSelected: selectedActivities.contains(activity),
                                            action: {
                                                toggleActivity(activity)
                                            }
                                        )
                                    }
                                }
                                .padding(.horizontal)
                            }
                            
                            Button(action: {
                                saveMood()
                            }) {
                                Text("저장")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(selectedMood != nil && moodViewModel.todayMood == nil ? AppColors.deepPink : Color.gray)
                                    .cornerRadius(12)
                                    .padding(.horizontal)
                            }
                            .disabled(selectedMood == nil || moodViewModel.todayMood != nil)
                            .padding(.top, 20)
                        }
                        .padding(.vertical)
                        .padding(.bottom, 100)
                        .frame(minHeight: geo.size.height)
                    }
                    .hideKeyboardWhenTappedAround()
                    .overlay(
                        ZStack {
                            if showingSuccessModal {
                                Color.black.opacity(0.4)
                                    .edgesIgnoringSafeArea(.all)
                                    .onTapGesture {
                                        withAnimation(.easeInOut) {
                                            showingSuccessModal = false
                                            presentationMode.wrappedValue.dismiss()
                                        }
                                    }
                                
                                SuccessSaveModal(
                                    mood: selectedMood,
                                    onDismiss: {
                                        withAnimation(.easeInOut) {
                                            showingSuccessModal = false
                                            moodViewModel.needsHomeRefresh = true
                                            tabSelection = 0
                                            presentationMode.wrappedValue.dismiss()
                                        }
                                    },
                                    onViewAnalysis: {
                                        withAnimation(.easeInOut) {
                                            showingSuccessModal = false
                                        }
                                        
                                        if let userId = userViewModel.currentUser?.id {
                                            moodViewModel.isLoading = true
                                            
                                            Task {
                                                do {
                                                    await moodViewModel.loadUserMoods(userId: userId)
                                                    
                                                    await MainActor.run {
                                                        tabSelection = 0
                                                        presentationMode.wrappedValue.dismiss()
                                                    }
                                                } catch {
                                                    await MainActor.run {
                                                        moodViewModel.isLoading = false
                                                        tabSelection = 0
                                                        presentationMode.wrappedValue.dismiss()
                                                    }
                                                }
                                            }
                                        } else {
                                            tabSelection = 0
                                            presentationMode.wrappedValue.dismiss()
                                        }
                                    },
                                    moodViewModel: moodViewModel
                                )
                                .transition(.scale)
                            }
                        }
                    )
                }
            } else {
                LoginRequiredView(
                    showAuthView: $showAuthView,
                    iconName: "lock.shield",
                    title: "기분을 기록하려면 로그인이 필요합니다",
                    description: "로그인하여 당신의 감정을 기록하고 감정 변화를 추적해보세요"
                )
            }
        }
        .navigationBarTitle("기분 기록", displayMode: .inline)
        .alert(isPresented: $showingErrorAlert) {
            Alert(
                title: Text("저장 실패"),
                message: Text(moodViewModel.errorMessage ?? "오류가 발생했습니다."),
                dismissButton: .default(Text("확인"))
            )
        }
        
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
    
    private func saveMood() {
        guard let mood = selectedMood, let userId = userViewModel.currentUser?.id else {
            return
        }
        
        if moodViewModel.todayMood != nil {
            showingErrorAlert = true
            return
        }
        
        withAnimation(.easeInOut) {
            showingSuccessModal = true
        }
        
        Task {
            await moodViewModel.saveMood(
                userId: userId,
                type: mood,
                note: note,
                activities: Array(selectedActivities)
            )
            
            await MainActor.run {
                if moodViewModel.errorMessage != nil {
                    showingSuccessModal = false
                    showingErrorAlert = true
                }
            }
        }
    }
    
    private func toggleActivity(_ activity: String) {
        if selectedActivities.contains(activity) {
            selectedActivities.remove(activity)
        } else {
            selectedActivities.insert(activity)
        }
    }
}

struct SuccessSaveModal: View {
    let mood: MoodType?
    let onDismiss: () -> Void
    let onViewAnalysis: () -> Void
    @ObservedObject var moodViewModel: MoodViewModel
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(AppColors.primaryPink)
                .padding(.top)
            
            if let selectedMood = mood {
                Text(selectedMood.emoji)
                    .font(.largeTitle)
                    .dynamicTypeSize(.large ... .xxxLarge)
            }
            
            Text("저장 완료!")
                .font(.title2)
                .fontWeight(.bold)
            
            if moodViewModel.isLoading {
                Text("감정 기록을 저장하는 중입니다...\n잠시만 기다려주세요.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            } else {
                Text("감정 기록이 저장되었습니다.\nAI 분석이 생성되었습니다.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            VStack(spacing: 12) {
                Button(action: {
                    onDismiss()
                    onViewAnalysis()
                }) {
                    Text("분석 보기")
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(AppColors.deepPink)
                        .cornerRadius(12)
                }
                .disabled(moodViewModel.isLoading)
                .opacity(moodViewModel.isLoading ? 0.6 : 1.0) 
                
                Button(action: onDismiss) {
                    Text("확인")
                        .fontWeight(.semibold)
                        .foregroundColor(AppColors.deepPink)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.clear)
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(AppColors.deepPink, lineWidth: 1.5)
                        )
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .frame(width: 300)
        .background(Color(.systemBackground))
        .cornerRadius(20)
        .shadow(radius: 10)
    }
}

struct MoodButton: View {
    let mood: MoodType
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Text(mood.emoji)
                    .font(.largeTitle)
                    .dynamicTypeSize(.large ... .xxxLarge)
                
                Text(mood.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            .frame(minWidth: 0, maxWidth: .infinity)
            .frame(height: 85)
            .padding(.vertical, 8)
            .padding(.horizontal, 4)
            .background(isSelected ? AppColors.primaryPink.opacity(0.2) : Color(.systemGray6))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? AppColors.primaryPink : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct ActivityButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .background(isSelected ? AppColors.secondaryPink : Color(.systemGray6))
                .cornerRadius(16)
        }
    }
}

struct MoodRecordView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationView {
                MoodRecordView(tabSelection: .constant(1))
                    .environmentObject(createMockUserViewModel(isLoggedIn: true))
                    .previewDisplayName("로그인 상태")
            }
            
            NavigationView {
                MoodRecordView(tabSelection: .constant(1))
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
