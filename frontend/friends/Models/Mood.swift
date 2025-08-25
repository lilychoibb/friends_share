import Foundation

enum MoodType: String, Codable, CaseIterable, Identifiable {
    case veryHappy = "very_happy"
    case happy = "happy"
    case neutral = "neutral"
    case sad = "sad"
    case verySad = "very_sad"
    case anxious = "anxious"
    case stressed = "stressed"
    case tired = "tired"
    case excited = "excited"
    case relaxed = "relaxed"
    
    var id: String { self.rawValue }
    
    var displayName: String {
        switch self {
        case .veryHappy: return "매우 행복"
        case .happy: return "행복"
        case .neutral: return "보통"
        case .sad: return "슬픔"
        case .verySad: return "매우 슬픔"
        case .anxious: return "불안"
        case .stressed: return "스트레스"
        case .tired: return "피곤"
        case .excited: return "신남"
        case .relaxed: return "편안"
        }
    }
    
    var emoji: String {
        switch self {
        case .veryHappy: return "😄"
        case .happy: return "😊"
        case .neutral: return "😐"
        case .sad: return "😔"
        case .verySad: return "😢"
        case .anxious: return "😰"
        case .stressed: return "😫"
        case .tired: return "😴"
        case .excited: return "🤩"
        case .relaxed: return "😌"
        }
    }
    
    var color: String {
        switch self {
        case .veryHappy: return "SoftYellow"
        case .happy: return "PastelPeach"
        case .neutral: return "LightGray"
        case .sad: return "SoftBlue"
        case .verySad: return "LightPurple"
        case .anxious: return "LightOrange"
        case .stressed: return "LightRed"
        case .tired: return "LightBrown"
        case .excited: return "BrightYellow"
        case .relaxed: return "SoftGreen"
        }
    }
    
    static func fromBackendString(_ backendString: String) -> MoodType? {
        if let moodType = MoodType(rawValue: backendString.lowercased()) {
            return moodType
        }
        
        let lowercased = backendString.lowercased()
        switch lowercased {
        case "very_happy":
            return .veryHappy
        case "happy":
            return .happy
        case "neutral":
            return .neutral
        case "sad":
            return .sad
        case "very_sad":
            return .verySad
        case "anxious":
            return .anxious
        case "stressed":
            return .stressed
        case "tired":
            return .tired
        case "excited":
            return .excited
        case "relaxed":
            return .relaxed
        default:
            return nil
        }
    }
}

struct Mood: Identifiable, Codable {
    var id: String
    var userId: String
    var type: MoodType
    var note: String
    var date: Date
    var activities: [String]
    
    enum CodingKeys: String, CodingKey {
        case id
        case userId
        case type
        case note
        case date
        case activities
    }
    
    init(id: String = UUID().uuidString, userId: String, type: MoodType, note: String = "", date: Date = Date(), activities: [String] = []) {
        self.id = id
        self.userId = userId
        self.type = type
        self.note = note
        self.date = date
        self.activities = activities
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        userId = try container.decode(String.self, forKey: .userId)
        
        let typeString = try container.decode(String.self, forKey: .type)
        type = MoodType.fromBackendString(typeString) ?? .neutral
        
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
