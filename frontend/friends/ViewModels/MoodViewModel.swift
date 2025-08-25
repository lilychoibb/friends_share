import Foundation
import Combine

@MainActor
class MoodViewModel: ObservableObject {
    @Published var userMoods: [Mood] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var todayMood: Mood?
    @Published var moodAnalysis: MoodAnalysisResponse?
    @Published var errorCode: String?
    @Published var needsHomeRefresh: Bool = false
    
    @Published var isLoadingAnalysis: Bool = false
    
    private let moodAlreadyExistsCode = "MOOD_ALREADY_EXISTS"
    
    private let moodService = MoodService.shared
    
    private var lastAnalysisRequestTime: Date?
    private let minAnalysisRequestInterval: TimeInterval = 2.0
    
    func getMoodsForTimeRange(userId: String, days: Int = 30) -> [Mood] {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -days, to: Date()) ?? Date()
        return userMoods.filter { $0.userId == userId && $0.date >= cutoffDate }
    }
    
    func loadUserMoods(userId: String) async {
        if userId.isEmpty { return }
        
        await MainActor.run {
            isLoading = true
        }
        
        let calendar = Calendar.current
        let today = Date()
        let thirtyDaysAgo = calendar.date(byAdding: .day, value: -30, to: today)!
        
        do {
            let response = try await moodService.fetchMoods(
                startDate: thirtyDaysAgo,
                endDate: today
            )
            
            await MainActor.run {
                self.userMoods = response
                self.isLoading = false
                self.errorMessage = nil
                
                self.todayMood = self.getTodayMood(userId: userId)
            }
        } catch {
            await MainActor.run {
                self.handleError(error)
            }
        }
    }
    
    func saveMood(userId: String, type: MoodType, note: String, activities: [String]) async {
        if userId.isEmpty { return }
        
        await MainActor.run {
            isLoading = true
            errorCode = nil
            
            if self.todayMood != nil {
                isLoading = false
                errorMessage = "오늘은 이미 감정을 기록하셨습니다. 하루에 한 번만 기록할 수 있습니다."
                errorCode = moodAlreadyExistsCode
            }
        }
        
        if self.todayMood != nil { return }
        
        do {
            let newMood = try await moodService.saveMood(
                type: type,
                note: note,
                activities: activities
            )
            
            await MainActor.run {
                self.userMoods.append(newMood)
                self.todayMood = newMood
                self.isLoading = false
                self.errorMessage = nil
                self.errorCode = nil
                self.needsHomeRefresh = true
            }
            
            try await Task.sleep(nanoseconds: 500_000_000)
            
            let analysis = try await moodService.fetchMoodAnalysis()
            
            await MainActor.run {
                self.moodAnalysis = analysis
            }
        } catch {
            await MainActor.run {
                self.handleError(error)
            }
        }
    }
    
    func loadMoodAnalysis(userId: String) async {
        print("DEBUG: loadMoodAnalysis called for userId: \(userId)")
        
        if userId.isEmpty { 
            print("DEBUG: loadMoodAnalysis - userId is empty")
            return 
        }
        
        let now = Date()
        if let lastRequestTime = lastAnalysisRequestTime,
           now.timeIntervalSince(lastRequestTime) < minAnalysisRequestInterval {
            print("DEBUG: loadMoodAnalysis - too soon since last request (\(now.timeIntervalSince(lastRequestTime))s)")
            return
        }
        
        if isLoadingAnalysis { 
            print("DEBUG: loadMoodAnalysis - already loading")
            return 
        }
        
        print("DEBUG: loadMoodAnalysis - starting API call")
        
        await MainActor.run {
            isLoadingAnalysis = true
            lastAnalysisRequestTime = now
        }
        
        do {
            let analysis = try await moodService.fetchMoodAnalysis()
            
            await MainActor.run {
                print("DEBUG: loadMoodAnalysis - API call successful")
                self.moodAnalysis = analysis
                self.isLoadingAnalysis = false
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                print("DEBUG: loadMoodAnalysis - API call failed: \(error)")
                self.isLoadingAnalysis = false
                self.handleError(error)
            }
        }
    }
    
    func refreshMoodAnalysis(userId: String) async {
        if userId.isEmpty { return }
        
        await MainActor.run {
            isLoadingAnalysis = true
        }
        
        do {
            let analysis = try await moodService.refreshMoodAnalysis()
            
            await MainActor.run {
                self.moodAnalysis = analysis
                self.isLoadingAnalysis = false
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.isLoadingAnalysis = false
                self.handleError(error)
            }
        }
    }
    
    func updateMood(id: String, type: MoodType, note: String, activities: [String]) async {
        await MainActor.run {
            isLoading = true
        }
        
        do {
            let updatedMood = try await moodService.updateMood(
                id: id,
                type: type,
                note: note,
                activities: activities
            )
            
            await MainActor.run {
                if let index = self.userMoods.firstIndex(where: { $0.id == id }) {
                    self.userMoods[index] = updatedMood
                }
                
                if Calendar.current.isDateInToday(updatedMood.date) {
                    self.todayMood = updatedMood
                }
                
                self.isLoading = false
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.handleError(error)
            }
        }
    }
    
    func deleteMood(id: String) async {
        await MainActor.run {
            isLoading = true
        }
        
        do {
            try await moodService.deleteMood(id: id)
            
            await MainActor.run {
                self.userMoods.removeAll { $0.id == id }
                
                if self.todayMood?.id == id {
                    self.todayMood = nil
                }
                
                self.isLoading = false
                self.errorMessage = nil
            }
        } catch {
            await MainActor.run {
                self.handleError(error)
            }
        }
    }
    
    func getTodayMood(userId: String) -> Mood? {
        if userId.isEmpty { return nil }
        
        let calendar = Calendar.current
        return userMoods.first { mood in
            mood.userId == userId && calendar.isDateInToday(mood.date)
        }
    }
    
    func getAIAnalysisText(userId: String) -> String {
        if userId.isEmpty {
            return "감정 분석을 위해 로그인해주세요."
        }
        
        if let analysis = moodAnalysis {
            return processAnalysisText(trimIncompleteLastSentence(analysis.analysisText))
        }
        
        if isLoadingAnalysis {
            return "감정 분석을 불러오는 중입니다. 잠시만 기다려 주세요."
        }
        
        let moodCount = userMoods.filter { $0.userId == userId }.count
        
        if moodCount == 0 {
            return "아직 감정 기록이 없어요. 오늘의 기분을 기록해보세요."
        }
        
        return "감정 분석을 불러오는 중입니다. 잠시만 기다려 주세요."
    }
    
    func requestAnalysisIfNeeded(userId: String) {
        if userId.isEmpty { 
            print("DEBUG: requestAnalysisIfNeeded - userId is empty")
            return 
        }
        
        if moodAnalysis != nil {
            print("DEBUG: requestAnalysisIfNeeded - analysis already exists")
            return
        }
        
        if isLoadingAnalysis {
            print("DEBUG: requestAnalysisIfNeeded - already loading")
            return
        }
        
        let moodCount = userMoods.filter { $0.userId == userId }.count
        if moodCount == 0 {
            print("DEBUG: requestAnalysisIfNeeded - no moods found")
            return
        }
        
        let now = Date()
        if let lastRequestTime = lastAnalysisRequestTime,
           now.timeIntervalSince(lastRequestTime) < minAnalysisRequestInterval {
            print("DEBUG: requestAnalysisIfNeeded - too soon since last request")
            return
        }
        
        print("DEBUG: requestAnalysisIfNeeded - starting analysis request")
        
        Task {
            await loadMoodAnalysis(userId: userId)
        }
    }
    
    private func processAnalysisText(_ text: String) -> String {
        var processedText = text
        
        processedText = processedText.replacingOccurrences(of: "**", with: "")
        processedText = processedText.replacingOccurrences(of: "__", with: "")
        processedText = processedText.replacingOccurrences(of: "*", with: "")
        processedText = processedText.replacingOccurrences(of: "_", with: "")
        processedText = processedText.replacingOccurrences(of: "##", with: "")
        processedText = processedText.replacingOccurrences(of: "#", with: "")
        
        let markdownRegexPatterns = [
            "\\*\\*([^\\*]+)\\*\\*",
            "\\*([^\\*]+)\\*",
            "__([^_]+)__",
            "_([^_]+)_",
            "`([^`]+)`"                   
        ]
        
        for pattern in markdownRegexPatterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: []) {
                let range = NSRange(location: 0, length: processedText.utf16.count)
                let matches = regex.matches(in: processedText, options: [], range: range)
                
                for match in matches.reversed() {
                    if let range1 = Range(match.range(at: 1), in: processedText) {
                        let textInsideMarkers = String(processedText[range1])
                        if let range0 = Range(match.range, in: processedText) {
                            processedText = processedText.replacingCharacters(in: range0, with: textInsideMarkers)
                        }
                    }
                }
            }
        }
        
        for moodType in MoodType.allCases {
            processedText = processedText.replacingOccurrences(
                of: moodType.rawValue, 
                with: moodType.displayName,
                options: .caseInsensitive
            )
            
            processedText = processedText.replacingOccurrences(
                of: moodType.rawValue.uppercased(), 
                with: moodType.displayName
            )
            
            let normalizedName = moodType.rawValue.replacingOccurrences(of: "_", with: " ")
            processedText = processedText.replacingOccurrences(
                of: normalizedName, 
                with: moodType.displayName,
                options: .caseInsensitive
            )
        }
        
        return processedText
    }
    
    private func trimIncompleteLastSentence(_ text: String) -> String {
        if text.isEmpty || text.hasSuffix(".") || text.hasSuffix("!") || text.hasSuffix("?") {
            return text
        }
        
        let lastPeriodIndex = text.lastIndex(of: ".")
        let lastExclamationIndex = text.lastIndex(of: "!")
        let lastQuestionIndex = text.lastIndex(of: "?")
        
        var indices: [String.Index] = []
        
        if let index = lastPeriodIndex {
            indices.append(index)
        }
        if let index = lastExclamationIndex {
            indices.append(index)
        }
        if let index = lastQuestionIndex {
            indices.append(index)
        }
        
        if let lastIndex = indices.max() {
            return String(text[...lastIndex])
        }
        
        return text
    }
    
    private func handleError(_ error: Error) {
        isLoading = false
        
        if let apiError = error as? APIError {
            errorMessage = apiError.message
            errorCode = apiError.errorCode
            
            if apiError.errorCode == moodAlreadyExistsCode {
                errorMessage = "오늘은 이미 감정을 기록하셨습니다. 하루에 한 번만 기록할 수 있습니다."
                
                if let userId = self.userMoods.first?.userId {
                    Task {
                        do {
                            if let todayMood = try await moodService.fetchTodayMood() {
                                await MainActor.run {
                                    self.todayMood = todayMood
                                }
                            }
                        } catch {
                        }
                    }
                }
            }
        } else {
            errorMessage = "오류가 발생했습니다. 다시 시도해주세요."
            errorCode = nil
        }
    }
    
    var isMoodAlreadyExistsError: Bool {
        return errorCode == moodAlreadyExistsCode
    }
} 
