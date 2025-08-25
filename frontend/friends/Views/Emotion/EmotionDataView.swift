import SwiftUI

struct EmotionDataView: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @StateObject private var moodViewModel = MoodViewModel()
    
    @State private var selectedTimeRange = TimeRange.month
    @State private var showAuthView = false
    @State private var isDataLoading = false
    @State private var dataLoadedSuccessfully = false
    
    enum TimeRange: String, CaseIterable, Identifiable {
        case week = "일주일"
        case month = "한 달"
        case threeMonths = "3개월"
        
        var id: String { rawValue }
        
        var days: Int {
            switch self {
            case .week:
                return 7
            case .month:
                return 30
            case .threeMonths:
                return 90
            }
        }
    }
    
    var body: some View {
        Group {
            if userViewModel.isLoggedIn {
                if isDataLoading {
                    loadingView
                } else {
                    loggedInView
                }
            } else {
                LoginRequiredView(
                    showAuthView: $showAuthView,
                    iconName: "chart.bar.xaxis.ascending",
                    title: "통계를 보려면 로그인이 필요합니다",
                    description: "로그인하여 당신의 감정 변화를 분석하고 트렌드를 확인해보세요"
                )
            }
        }
        .navigationBarTitle("감정 통계", displayMode: .inline)
        
        NavigationLink(destination: AuthView(), isActive: $showAuthView) {
            EmptyView()
        }
        .onChange(of: showAuthView) { newValue in
            if !newValue {
                showAuthView = false
            }
        }
        .onAppear {
            loadData()
        }
    }
    
    private func loadData() {
        if userViewModel.isLoggedIn {
            if let userId = userViewModel.currentUser?.id {
                isDataLoading = true
                dataLoadedSuccessfully = false
                
                Task {
                    await moodViewModel.loadUserMoods(userId: userId)
                    
                    try? await Task.sleep(nanoseconds: 100_000_000)
                    
                    await MainActor.run {
                        dataLoadedSuccessfully = true
                        isDataLoading = false
                    }
                }
            }
        }
    }
    
    private var loadingView: some View {
        VStack {
            ProgressView()
                .scaleEffect(1.5)
                .padding()
            
            Text("데이터를 불러오는 중입니다...")
                .font(.headline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
    
    private var loggedInView: some View {
        GeometryReader { geo in
            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 20) {
                    Picker("기간 선택", selection: $selectedTimeRange) {
                        ForEach(TimeRange.allCases) { range in
                            Text(range.rawValue).tag(range)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    
                    moodDataView
                }
                .padding(.vertical)
                .padding(.bottom, 100)
                .frame(minHeight: geo.size.height)
            }
        }
    }
    
    private var moodDataView: some View {
        Group {
            if let userId = userViewModel.currentUser?.id {
                let moods = moodViewModel.getMoodsForTimeRange(userId: userId, days: selectedTimeRange.days)
                
                if !dataLoadedSuccessfully {
                    loadingView
                } else if moods.isEmpty {
                    emptyMoodCardsView
                } else {
                    moodCardsView(moods: moods)
                }
            } else {
                EmptyDataView()
            }
        }
    }
    
    private var emptyMoodCardsView: some View {
        VStack(spacing: 20) {
            emptyCardView(title: "감정 분포", systemImage: "chart.bar")
                .padding(.horizontal)
            
            emptyCardView(title: "감정 타임라인", systemImage: "timeline.selection")
                .padding(.horizontal)
            
            emptyCardView(title: "활동별 감정 상관관계", systemImage: "person.fill.questionmark")
                .padding(.horizontal)
            
            NavigationLink(destination: MoodRecordView(tabSelection: .constant(0))) {
                Text("기분 기록하기")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding()
                    .background(AppColors.deepPink)
                    .cornerRadius(8)
                    .padding(.top, 20)
            }
        }
    }
    
    private func emptyCardView(title: String, systemImage: String) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
            
            VStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 32))
                    .foregroundColor(.secondary)
                    .padding(.bottom, 8)
                
                Text("이 기간의 데이터가 없습니다")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("다른 기간을 선택하거나 감정을 기록해보세요")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 30)
        }
        .padding()
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(12)
    }
    
    private func moodCardsView(moods: [Mood]) -> some View {
        VStack(spacing: 20) {
            MoodDistributionCard(moods: moods)
                .padding(.horizontal)
            
            MoodTimelineCard(moods: moods)
                .padding(.horizontal)
            
            ActivityCorrelationCard(moods: moods)
                .padding(.horizontal)
        }
    }
}

struct MoodDistributionCard: View {
    let moods: [Mood]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("감정 분포")
                .font(.headline)
            
            let distribution = calculateMoodDistribution()
            
            VStack(spacing: 12) {
                HStack(alignment: .top, spacing: 4) {
                    ForEach(Array(MoodType.allCases.prefix(5))) { moodType in
                        moodDistributionBar(for: moodType, in: distribution)
                    }
                }
                
                HStack(alignment: .top, spacing: 4) {
                    ForEach(Array(MoodType.allCases.suffix(5))) { moodType in
                        moodDistributionBar(for: moodType, in: distribution)
                    }
                }
            }
        }
        .padding()
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(12)
    }
    
    private func moodDistributionBar(for moodType: MoodType, in distribution: [MoodType: Int]) -> some View {
        let count = distribution[moodType] ?? 0
        let percentage = calculatePercentage(count: count)
        
        return VStack(spacing: 4) {
            Text("\(Int(percentage))%")
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.secondary)
                .frame(width: 35, height: 16, alignment: .center)
            
            ZStack(alignment: .bottom) {
                RoundedRectangle(cornerRadius: 6)
                    .frame(height: 100) // Reduced height
                    .foregroundColor(Color(.systemGray6))
                
                RoundedRectangle(cornerRadius: 6)
                    .frame(height: max(1, 100 * CGFloat(percentage) / 100.0))
                    .foregroundColor(getColorForMood(moodType))
            }
            
            Text(moodType.emoji)
                .font(.title3)
                .frame(height: 25) // Slightly smaller fixed height
        }
        .frame(maxWidth: .infinity)
    }
    
    private func calculateMoodDistribution() -> [MoodType: Int] {
        var distribution: [MoodType: Int] = [:]
        
        for mood in moods {
            distribution[mood.type, default: 0] += 1
        }
        
        return distribution
    }
    
    private func calculatePercentage(count: Int) -> Double {
        guard !moods.isEmpty else { return 0 }
        return Double(count) / Double(moods.count) * 100.0
    }
    
    private func getColorForMood(_ mood: MoodType) -> Color {
        return AppColors.colorForMood(mood)
    }
}

struct MoodTimelineCard: View {
    let moods: [Mood]
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd"
        return formatter
    }()
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("감정 타임라인")
                .font(.headline)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(sortedMoods) { mood in
                        VStack {
                            Text(mood.type.emoji)
                                .font(.title2)
                            
                            Text(dateFormatter.string(from: mood.date))
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                        .padding(.horizontal, 4)
                        .background(Color(.systemGray6))
                        .cornerRadius(8)
                    }
                }
                .padding(.vertical, 8)
            }
        }
        .padding()
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(12)
    }
    
    private var sortedMoods: [Mood] {
        return moods.sorted { $0.date < $1.date }
    }
}

struct ActivityCorrelationCard: View {
    let moods: [Mood]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("활동별 감정 상관관계")
                .font(.headline)
            
            let correlations = calculateActivityCorrelations()
            
            if correlations.isEmpty {
                Text("아직 충분한 활동 데이터가 없습니다.")
                    .foregroundColor(.secondary)
                    .padding(.vertical, 20)
                    .frame(maxWidth: .infinity)
            } else {
                activityCorrelationsList(correlations: correlations)
            }
        }
        .padding()
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(12)
    }
    
    private func activityCorrelationsList(correlations: [String: ActivityCorrelation]) -> some View {
        VStack(spacing: 8) {
            ForEach(Array(correlations.keys.sorted()), id: \.self) { activity in
                if let correlation = correlations[activity] {
                    activityCorrelationRow(activity: activity, correlation: correlation)
                }
            }
        }
    }
    
    private func activityCorrelationRow(activity: String, correlation: ActivityCorrelation) -> some View {
        HStack {
            Text(activity)
                .font(.subheadline)
                .frame(width: 60, alignment: .leading)
            
            Text(correlation.emoji)
                .font(.title3)
                .frame(width: 40)
            
            let progressValue = Double(correlation.count) / Double(countActivityOccurrences(activity))
            
            ProgressView(value: progressValue)
                .progressViewStyle(LinearProgressViewStyle(tint: getColorForMood(correlation.mood).opacity(0.8)))
            
            Text("\(correlation.count)회")
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 40)
        }
    }
    
    private struct ActivityCorrelation {
        let mood: MoodType
        let count: Int
        
        var emoji: String {
            return mood.emoji
        }
    }
    
    private func calculateActivityCorrelations() -> [String: ActivityCorrelation] {
        var activityMoodCounts: [String: [MoodType: Int]] = [:]
        
        for mood in moods {
            for activity in mood.activities {
                activityMoodCounts[activity, default: [:]][mood.type, default: 0] += 1
            }
        }
        
        var correlations: [String: ActivityCorrelation] = [:]
        
        for (activity, moodCounts) in activityMoodCounts {
            if let (mood, count) = moodCounts.max(by: { $0.value < $1.value }) {
                correlations[activity] = ActivityCorrelation(mood: mood, count: count)
            }
        }
        
        return correlations
    }
    
    private func countActivityOccurrences(_ activity: String) -> Int {
        return moods.filter { $0.activities.contains(activity) }.count
    }
    
    private func getColorForMood(_ mood: MoodType) -> Color {
        return AppColors.colorForMood(mood)
    }
}

struct EmptyDataView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 60, weight: .regular))
                .dynamicTypeSize(.large ... .accessibility3)
                .foregroundColor(.secondary)
            
            Text("아직 데이터가 없습니다")
                .font(.title3)
                .fontWeight(.medium)
            
            Text("기분을 기록하면 통계가 여기에 표시됩니다")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            NavigationLink(destination: MoodRecordView()) {
                Text("기분 기록하기")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding()
                    .background(AppColors.deepPink)
                    .cornerRadius(8)
                    .padding(.top, 10)
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
    }
}

struct EmotionDataView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            NavigationView {
                EmotionDataView()
                    .environmentObject(createMockUserViewModel(isLoggedIn: true))
                    .previewDisplayName("로그인 상태")
            }
            
            NavigationView {
                EmotionDataView()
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
