import Foundation

struct MoodRequest: Encodable {
    let type: String
    let note: String
    let activities: [String]
    let date: String
    
    init(type: MoodType, note: String, activities: [String], date: Date = Date()) {
        self.type = type.rawValue
        self.note = note
        self.activities = activities
        self.date = ISO8601DateFormatter().string(from: date)
    }
}

struct MoodResponse: Decodable {
    let id: String
    let userId: String
    let type: String
    let note: String
    let activities: [String]
    let date: Date
    
    var moodType: MoodType {
        return MoodType.fromBackendString(type) ?? .neutral
    }
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId
        case type
        case note
        case activities
        case date
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        userId = try container.decode(String.self, forKey: .userId)
        type = try container.decode(String.self, forKey: .type)
        note = try container.decode(String.self, forKey: .note)
        activities = try container.decode([String].self, forKey: .activities)
        

        let dateString = try container.decode(String.self, forKey: .date)
        if let date = ISO8601DateFormatter().date(from: dateString) {
            self.date = date
        } else {
            self.date = Date()
        }
    }
}

struct MoodListResponse: Decodable {
    let moods: [MoodResponse]
    let total: Int
    let page: Int
    let limit: Int
}

struct MoodAnalysisResponse: Decodable {
    let mostFrequentMood: String
    let happinessPercentage: Double
    let streakDays: Int
    let totalCount: Int64
    let mostCommonWeather: String?
    let averageTemperature: Double?
    let analysisText: String
    let analysisDate: Date
    
    enum CodingKeys: String, CodingKey {
        case mostFrequentMood
        case happinessPercentage
        case streakDays
        case totalCount
        case mostCommonWeather
        case averageTemperature
        case analysisText
        case analysisDate
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        mostFrequentMood = try container.decodeIfPresent(String.self, forKey: .mostFrequentMood) ?? ""
        happinessPercentage = try container.decode(Double.self, forKey: .happinessPercentage)
        streakDays = try container.decode(Int.self, forKey: .streakDays)
        totalCount = try container.decode(Int64.self, forKey: .totalCount)
        mostCommonWeather = try container.decodeIfPresent(String.self, forKey: .mostCommonWeather)
        averageTemperature = try container.decodeIfPresent(Double.self, forKey: .averageTemperature)
        analysisText = try container.decode(String.self, forKey: .analysisText)
        

        if let dateString = try container.decodeIfPresent(String.self, forKey: .analysisDate) {
            if let date = ISO8601DateFormatter().date(from: dateString) {
                self.analysisDate = date
            } else {
                self.analysisDate = Date()
            }
        } else {
            self.analysisDate = Date()
        }
    }
}

struct MoodStatResponse: Decodable {
    let date: Date
    let moodCounts: [String: Int]
    let primaryMood: String
    
    enum CodingKeys: String, CodingKey {
        case date
        case moodCounts
        case primaryMood
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        moodCounts = try container.decode([String: Int].self, forKey: .moodCounts)
        primaryMood = try container.decode(String.self, forKey: .primaryMood)
        

        let dateString = try container.decode(String.self, forKey: .date)
        if let date = ISO8601DateFormatter().date(from: dateString) {
            self.date = date
        } else {
            self.date = Date()
        }
    }
}

class MoodService {
    static let shared = MoodService()
    private let apiService = APIService.shared
    
    private init() {}
    

    func saveMood(type: MoodType, note: String, activities: [String], date: Date = Date()) async throws -> Mood {
        let moodRequest = MoodRequest(type: type, note: note, activities: activities, date: date)
        

        let parameters = try moodRequest.asDictionary()
        
        let response: ApiResponse<MoodResponse> = try await apiService.request(
            endpoint: "v1/moods",
            method: .post,
            parameters: parameters
        )
        

        return Mood(
            id: response.data.id,
            userId: response.data.userId,
            type: response.data.moodType,
            note: response.data.note,
            date: response.data.date,
            activities: response.data.activities
        )
    }
    

    func fetchMood(id: String) async throws -> Mood {
        let response: ApiResponse<MoodResponse> = try await apiService.request(endpoint: "v1/moods/\(id)")
        

        return Mood(
            id: response.data.id,
            userId: response.data.userId,
            type: response.data.moodType,
            note: response.data.note,
            date: response.data.date,
            activities: response.data.activities
        )
    }
    

    func fetchTodayMood() async throws -> Mood? {
        do {
            let response: ApiResponse<MoodResponse> = try await apiService.request(
                endpoint: "v1/moods/today",
                method: .get
            )
            
    
            return Mood(
                id: response.data.id,
                userId: response.data.userId,
                type: response.data.moodType,
                note: response.data.note,
                date: response.data.date,
                activities: response.data.activities
            )
        } catch APIError.serverError(let statusCode, _, _) where statusCode == 404 {
            return nil
        } catch {
            throw error
        }
    }
    
    func fetchMoods(startDate: Date, endDate: Date, page: Int = 1, limit: Int = 20) async throws -> [Mood] {
        let dateFormatter = ISO8601DateFormatter()
        
        let parameters: [String: Any] = [
            "startDate": dateFormatter.string(from: startDate),
            "endDate": dateFormatter.string(from: endDate),
            "page": page,
            "limit": limit
        ]
        
        let response: ApiResponse<MoodListResponse> = try await apiService.request(
            endpoint: "v1/moods",
            method: .get,
            parameters: parameters
        )
        
        return response.data.moods.map { moodResponse in
            Mood(
                id: moodResponse.id,
                userId: moodResponse.userId,
                type: moodResponse.moodType,
                note: moodResponse.note,
                date: moodResponse.date,
                activities: moodResponse.activities
            )
        }
    }
    
    func updateMood(id: String, type: MoodType, note: String, activities: [String]) async throws -> Mood {
        let moodRequest = MoodRequest(type: type, note: note, activities: activities)
        

        let parameters = try moodRequest.asDictionary()
        
        let response: ApiResponse<MoodResponse> = try await apiService.request(
            endpoint: "v1/moods/\(id)",
            method: .put,
            parameters: parameters
        )
        

        return Mood(
            id: response.data.id,
            userId: response.data.userId,
            type: response.data.moodType,
            note: response.data.note,
            date: response.data.date,
            activities: response.data.activities
        )
    }
    
    func deleteMood(id: String) async throws {
        try await apiService.request(
            endpoint: "v1/moods/\(id)",
            method: .delete
        ) as ApiResponse<EmptyResponse>
    }
    
    func fetchMoodAnalysis(startDate: Date? = nil, endDate: Date? = nil) async throws -> MoodAnalysisResponse {
        var parameters: [String: Any] = [:]
        
        let dateFormatter = ISO8601DateFormatter()
        
        if let startDate = startDate {
            parameters["startDate"] = dateFormatter.string(from: startDate)
        }
        
        if let endDate = endDate {
            parameters["endDate"] = dateFormatter.string(from: endDate)
        }
        
        let rawResponse = try await apiService.requestRaw(
            endpoint: "v1/moods/analysis",
            method: .get,
            parameters: parameters
        )
        
        do {
            let wrappedResponse = try JSONDecoder().decode(ApiResponse<MoodAnalysisResponse>.self, from: rawResponse)
            return wrappedResponse.data
        } catch {
            do {
                return try JSONDecoder().decode(MoodAnalysisResponse.self, from: rawResponse)
            } catch {
                throw APIError.decodingFailed(error)
            }
        }
    }
    
    func refreshMoodAnalysis(startDate: Date? = nil, endDate: Date? = nil) async throws -> MoodAnalysisResponse {
        var parameters: [String: Any] = [:]
        
        let dateFormatter = ISO8601DateFormatter()
        
        if let startDate = startDate {
            parameters["startDate"] = dateFormatter.string(from: startDate)
        }
        
        if let endDate = endDate {
            parameters["endDate"] = dateFormatter.string(from: endDate)
        }
        
        let rawResponse = try await apiService.requestRaw(
            endpoint: "v1/moods/analysis/refresh",
            method: .post,
            parameters: parameters
        )
        
        do {
            let wrappedResponse = try JSONDecoder().decode(ApiResponse<MoodAnalysisResponse>.self, from: rawResponse)
            return wrappedResponse.data
        } catch {
            do {
                return try JSONDecoder().decode(MoodAnalysisResponse.self, from: rawResponse)
            } catch {
                throw APIError.decodingFailed(error)
            }
        }
    }
    
    func fetchMoodStats(period: StatsPeriod, date: Date) async throws -> [MoodStatResponse] {
        let dateFormatter = ISO8601DateFormatter()
        
        let parameters: [String: Any] = [
            "period": period.rawValue,
            "date": dateFormatter.string(from: date)
        ]
        
        let response: ApiResponse<[MoodStatResponse]> = try await apiService.request(
            endpoint: "v1/moods/stats",
            method: .get,
            parameters: parameters
        )
        
        return response.data
    }
}

enum StatsPeriod: String {
    case daily = "daily"
    case weekly = "weekly"
    case monthly = "monthly"
    case yearly = "yearly"
} 
