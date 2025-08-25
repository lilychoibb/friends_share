import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var userViewModel: UserViewModel
    @StateObject private var weatherViewModel = WeatherViewModel()
    @StateObject private var moodViewModel = MoodViewModel()
    
    @State private var currentDate = Date()
    @State private var greeting: String = ""
    @State private var navigateToMoodRecord = false
    @State private var showAuthView = false
    @State private var isTabActive: Bool = false
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    VStack(alignment: .leading) {
                        Text(greeting)
                            .font(.title)
                            .fontWeight(.bold)
                        
                        if let user = userViewModel.currentUser {
                            Text("\(user.username)님")
                                .font(.title2)
                                .fontWeight(.medium)
                        }
                    }
                    
                    Spacer()
                    
                }
                .padding(.horizontal)
                
                WeatherCard(weatherViewModel: weatherViewModel)
                    .padding(.horizontal)
                
                AIAnalysisCard(moodViewModel: moodViewModel, userId: userViewModel.currentUser?.id ?? "")
                    .padding(.horizontal)
                
                TodayMoodCard(moodViewModel: moodViewModel, userId: userViewModel.currentUser?.id ?? "")
                    .padding(.horizontal)
                
                Button(action: {
                    if userViewModel.isLoggedIn {
                        navigateToMoodRecord = true
                    } else {
                        showAuthView = true
                    }
                }) {
                    HStack {
                        Image(systemName: "heart.fill")
                            .foregroundColor(.white)
                        
                        Text("오늘 기분 기록하기")
                            .fontWeight(.semibold)
                            .foregroundColor(.white)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(userViewModel.isLoggedIn ?
                                AppColors.deepPink : AppColors.primaryPink)
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                NavigationLink(destination: MoodRecordView(), isActive: $navigateToMoodRecord) {
                    EmptyView()
                }
                
                if userViewModel.isLoggedIn {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("최근 감정 기록")
                            .font(.headline)
                            .padding(.horizontal)
                        
                        if moodViewModel.userMoods.isEmpty {
                            Text("아직 기록된 감정이 없어요.")
                                .foregroundColor(.secondary)
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(Color(.systemGray6))
                                .cornerRadius(12)
                                .padding(.horizontal)
                        } else {
                            ForEach(moodViewModel.userMoods.prefix(5)) { mood in
                                MoodListItem(mood: mood)
                                    .padding(.horizontal)
                            }
                        }
                    }
                } else {
                    VStack(spacing: 20) {
                        Text("로그인하여 감정을 기록하고 관리해보세요")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                        
                        Button(action: {
                            showAuthView = true
                        }) {
                            Text("로그인하기")
                                .fontWeight(.semibold)
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(AppColors.deepPink)
                                .cornerRadius(12)
                        }
                        .padding(.horizontal)
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    .padding(.horizontal)
                }
                
                NavigationLink(destination: AuthView(), isActive: $showAuthView) {
                    EmptyView()
                }
                .onChange(of: showAuthView) { newValue in
                    if !newValue {
                        showAuthView = false
                    }
                }
            }
            .padding(.vertical)
        }
        .navigationBarTitle("홈", displayMode: .inline)
        .onAppear {
            updateGreeting()
            weatherViewModel.fetchWeather()
            
            if let userId = userViewModel.currentUser?.id {
                Task {
                    await moodViewModel.loadUserMoods(userId: userId)
                }
            }
            
            isTabActive = true
        }
        .onDisappear {
            isTabActive = false
        }
        .onChange(of: isTabActive) { isActive in
            if isActive && moodViewModel.needsHomeRefresh {
                if let userId = userViewModel.currentUser?.id {
                    Task {
                        await moodViewModel.loadUserMoods(userId: userId)
                        moodViewModel.needsHomeRefresh = false
                    }
                }
            }
        }
    }
    
    private func updateGreeting() {
        let hour = Calendar.current.component(.hour, from: currentDate)
        
        switch hour {
        case 6..<12:
            greeting = "좋은 아침이에요,"
        case 12..<17:
            greeting = "좋은 오후에요,"
        case 17..<22:
            greeting = "좋은 저녁이에요,"
        default:
            greeting = "안녕하세요,"
        }
    }
}

struct MoodListItem: View {
    let mood: Mood
    
    var body: some View {
        HStack {
            Text(mood.type.emoji)
                .font(.title)
            
            VStack(alignment: .leading) {
                Text(mood.type.displayName)
                    .font(.headline)
                
                if !mood.note.isEmpty {
                    Text(mood.note)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                Text(formattedDate(mood.date))
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
    
    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy년 MM월 dd일"
        return formatter.string(from: date)
    }
}

struct WeatherCard: View {
    @ObservedObject var weatherViewModel: WeatherViewModel
    
    var body: some View {
        VStack {
            if weatherViewModel.isLoading {
                ProgressView()
                    .frame(height: 120)
            } else if let weather = weatherViewModel.weatherData {
                VStack(spacing: 0) {
                    HStack(alignment: .center) {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(weather.name)
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            Text("\(Int(weather.main.temp))°C")
                                .font(.largeTitle)
                                .fontWeight(.bold)
                            
                            Text("체감 온도: \(Int(weather.main.feels_like))°C")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing) {
                            if let condition = weather.weather.first {
                                getWeatherIcon(condition: condition.main)
                                    .font(.system(size: 50))
                                    .foregroundColor(.blue)
                                
                                Text(koreanWeatherDescription(for: condition.main))
                                    .font(.headline)
                            }
                        }
                    }
                    .padding()
                    .background(Color(.systemGray6))
                    .cornerRadius(12)
                    
                    HStack {
                        Text("날씨 정보:")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Image(systemName: "apple.logo")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Text("Weather |")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Link("출처", destination: URL(string: "https://weatherkit.apple.com/legal-attribution.html")!)
                            .font(.caption2)
                            .foregroundColor(.blue)
                    }
                    .padding(.top, 2)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
            } else if weatherViewModel.isLocationFetching {
                VStack(spacing: 16) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.2)
                    
                    Text("현재 위치의 날씨 정보를 가져오고 있어요...")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.center)
                }
                .frame(height: 120)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else if weatherViewModel.locationAuthStatus == .denied || weatherViewModel.locationAuthStatus == .restricted {
                HStack(spacing: 16) {
                    Image(systemName: "location.slash.fill")
                        .font(.system(size: 28))
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("위치 정보로 더 정확한 분석이 가능해요")
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Text("설정에서 위치 접근을 허용하면 현재 위치의 날씨와 함께 감정을 기록할 수 있어요.")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray6))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .strokeBorder(Color.blue.opacity(0.3), lineWidth: 1)
                        )
                )
            } else if let error = weatherViewModel.errorMessage {
                VStack(spacing: 12) {
                    VStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundColor(.orange)
                            .font(.system(size: 28))
                        
                        Text("날씨 정보를 불러오는 중 문제가 발생했어요")
                            .font(.headline)
                            .foregroundColor(.primary)
                            .fixedSize(horizontal: false, vertical: true)
                            .multilineTextAlignment(.center)
                    
                        if !error.isEmpty {
                            Text("잠시 후 다시 시도해주세요.")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                                .multilineTextAlignment(.center)
                                .padding(.top, 4)
                        }
                    }
                    
                    Button(action: {
                        weatherViewModel.fetchWeather()
                    }) {
                        Text("다시 시도")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                            .padding(.horizontal, 24)
                            .padding(.vertical, 8)
                            .background(Color.blue)
                            .cornerRadius(8)
                    }
                    .padding(.top, 8)
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.systemGray6))
                .cornerRadius(12)
            } else {
                VStack {
                    Text("날씨 정보를 불러오는 중...")
                        .foregroundColor(.secondary)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                }
            }
        }
        .onAppear {
            if weatherViewModel.weatherData == nil && !weatherViewModel.isLoading {
                weatherViewModel.fetchWeather()
            }
        }
    }
    
    func getWeatherIcon(condition: String) -> Image {
        switch condition {
        case "Clear":
            return Image(systemName: "sun.max.fill")
        case "Clouds":
            return Image(systemName: "cloud.fill")
        case "Rain", "Drizzle":
            return Image(systemName: "cloud.rain.fill")
        case "Thunderstorm":
            return Image(systemName: "cloud.bolt.fill")
        case "Snow":
            return Image(systemName: "snow")
        case "Mist", "Fog", "Haze":
            return Image(systemName: "cloud.fog.fill")
        default:
            return Image(systemName: "cloud.fill")
        }
    }
    
    func koreanWeatherDescription(for condition: String) -> String {
        switch condition {
        case "Clear":
            return "맑음"
        case "Clouds":
            return "구름"
        case "Rain":
            return "비"
        case "Drizzle":
            return "이슬비"
        case "Thunderstorm":
            return "천둥번개"
        case "Snow":
            return "눈"
        case "Mist":
            return "안개"
        case "Fog":
            return "안개"
        case "Haze":
            return "연무"
        default:
            return condition
        }
    }
}

struct AIAnalysisCard: View {
    @ObservedObject var moodViewModel: MoodViewModel
    let userId: String
    @State private var isExpanded = false
    
    var showRefreshButton: Bool {
        let userMoodCount = moodViewModel.userMoods.filter { $0.userId == userId }.count
        
        let hasValidAnalysis = moodViewModel.moodAnalysis != nil && moodViewModel.moodAnalysis!.totalCount > 0
        
        return !userId.isEmpty && (userMoodCount >= 1 || hasValidAnalysis)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "brain.head.profile")
                    .font(.title2)
                    .foregroundColor(.purple)
                
                Text("AI 분석")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Spacer()
                
                if showRefreshButton {
                    Button(action: {
                        refreshAnalysis()
                    }) {
                        Image(systemName: moodViewModel.isLoadingAnalysis ? "arrow.triangle.2.circlepath.circle.fill" : "arrow.triangle.2.circlepath.circle")
                            .font(.title3)
                            .foregroundColor(.purple)
                    }
                    .disabled(moodViewModel.isLoadingAnalysis)
                }
            }
            
            if moodViewModel.isLoadingAnalysis {
                HStack {
                    Spacer()
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                    Spacer()
                }
                .padding(.vertical, 8)
            } else {
                let analysisText = moodViewModel.getAIAnalysisText(userId: userId)
                
                VStack(alignment: .leading, spacing: 8) {
                    Text(analysisText)
                        .font(.body)
                        .lineLimit(isExpanded ? nil : 3)
                        .padding(.vertical, 4)
                    
                    if isTextTruncated(text: analysisText) {
                        Button(action: {
                            withAnimation {
                                isExpanded.toggle()
                            }
                        }) {
                            Text(isExpanded ? "접기" : "더보기")
                                .font(.footnote)
                                .fontWeight(.medium)
                                .foregroundColor(.purple)
                                .padding(.vertical, 4)
                        }
                    }
                }
                .padding(.vertical, 4)
            }
            
            if let analysis = moodViewModel.moodAnalysis, 
               (analysis.mostCommonWeather != nil || analysis.averageTemperature != nil) {
                Divider()
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("날씨 데이터")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    if let weather = analysis.mostCommonWeather {
                        Text("가장 많이 경험한 날씨: \(weather)")
                            .font(.caption)
                    }
                    
                    if let temp = analysis.averageTemperature {
                        Text(String(format: "평균 기온: %.1f°C", temp))
                            .font(.caption)
                    }
                    
                    HStack {
                        Text("날씨 정보:")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Image(systemName: "apple.logo")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Text("Weather |")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                        
                        Link("출처", destination: URL(string: "https://weatherkit.apple.com/legal-attribution.html")!)
                            .font(.caption2)
                            .foregroundColor(.blue)
                    }
                    .padding(.top, 2)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                }
                .padding(.top, 4)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .onAppear {
            moodViewModel.requestAnalysisIfNeeded(userId: userId)
        }
    }
    
    private func refreshAnalysis() {
        Task {
            await moodViewModel.refreshMoodAnalysis(userId: userId)
            
            try? await Task.sleep(nanoseconds: 1_000_000_000)
        }
    }
    
    private func isTextTruncated(text: String) -> Bool {
        let approximateCharsPerLine = 35
        let totalLines = Double(text.count) / Double(approximateCharsPerLine)
        
        let newLineCount = text.filter { $0 == "\n" }.count
        
        return (totalLines > 3) || (newLineCount > 2)
    }
}

struct TodayMoodCard: View {
    @ObservedObject var moodViewModel: MoodViewModel
    let userId: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "heart.circle.fill")
                    .font(.title2)
                    .foregroundColor(.red)
                
                Text("오늘의 기분")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Spacer()
            }
            
            if let todayMood = moodViewModel.getTodayMood(userId: userId) {
                HStack(spacing: 20) {
                    Text(todayMood.type.emoji)
                        .font(.largeTitle)
                        .dynamicTypeSize(.large ... .accessibility2)
                    
                    VStack(alignment: .leading) {
                        Text(todayMood.type.displayName)
                            .font(.headline)
                        
                        if !todayMood.note.isEmpty {
                            Text(todayMood.note)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding(.vertical, 8)
            } else {
                Text("아직 오늘의 기분을 기록하지 않았어요.")
                    .foregroundColor(.secondary)
                    .padding(.vertical, 8)
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            HomeView()
                .environmentObject(UserViewModel())
                .previewDisplayName("HomeView")
        }
        
        NavigationView {
            AuthView()
                .environmentObject(UserViewModel())
                .previewDisplayName("AuthView")
        }
    }
} 
