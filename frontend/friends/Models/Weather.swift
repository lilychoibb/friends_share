import Foundation
import WeatherKit

struct Weather: Codable, Identifiable {
    var id: UUID = UUID()
    var condition: String
    var temperature: Double?
    var humidity: Int?
    var location: String?
    var date: Date
    
    enum CodingKeys: String, CodingKey {
        case id, condition, temperature, humidity, location, date
    }
    
    init(condition: String, temperature: Double? = nil, humidity: Int? = nil, 
         location: String? = nil, date: Date = Date()) {
        self.condition = condition
        self.temperature = temperature
        self.humidity = humidity
        self.location = location
        self.date = date
    }
    
    init(from currentWeather: CurrentWeather, location: String? = nil) {
        self.condition = currentWeather.condition.description
        self.temperature = currentWeather.temperature.value
        self.humidity = Int(currentWeather.humidity * 100)
        self.location = location
        self.date = Date()
    }
}

struct WeatherDataRequest: Codable {
    var condition: String
    var temperature: Double?
    var humidity: Int?
    var location: String?
    var date: Date
    
    init(from weather: Weather) {
        self.condition = weather.condition
        self.temperature = weather.temperature
        self.humidity = weather.humidity
        self.location = weather.location
        self.date = weather.date
    }
}

struct WeatherDataResponse: Codable, Identifiable {
    var id: String
    var userId: String
    var condition: String
    var temperature: Double?
    var humidity: Int?
    var location: String?
    var date: Date
    
    enum CodingKeys: String, CodingKey {
        case id, userId, condition, temperature, humidity, location, date
    }
} 
