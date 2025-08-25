import Foundation
import CoreLocation
import WeatherKit

struct WeatherResponse: Decodable {
    let location: String
    let temperature: Double
    let feelsLike: Double
    let humidity: Int
    let windSpeed: Double
    let condition: String
    let icon: String
    let updatedAt: Date
}

class WeatherService {
    static let shared = WeatherService()
    private let apiService = APIService.shared
    private let locationManager = CLLocationManager()
    private let weatherService = WeatherKit.WeatherService.shared
    
    private init() {}
    
    func fetchCurrentLocationWeather() async throws -> Weather {
        guard let location = await getCurrentLocation() else {
            throw WeatherError.locationNotAvailable
        }
        
        do {
            let weather = try await fetchWeatherFromKit(for: location)
            
            return weather
        } catch {
            throw error
        }
    }
    
    private func fetchWeatherFromKit(for location: CLLocation) async throws -> Weather {
        let locationName = await getLocationName(for: location)
        
        do {
            print("WeatherKit에서 날씨 데이터 요청 중... (\(location.coordinate.latitude), \(location.coordinate.longitude))")
            let currentWeather = try await weatherService.weather(for: location, including: .current)
            
            print("WeatherKit 날씨 데이터 수신 성공")
            return Weather(from: currentWeather, location: locationName)
        } catch {
            print("WeatherKit 오류 발생: \(error.localizedDescription)")
            
            if let nsError = error as NSError? {
                print("오류 도메인: \(nsError.domain), 코드: \(nsError.code)")
                
                if nsError.localizedDescription.contains("notAuthenticated") || nsError.domain == "WeatherKitError" {
                    print("WeatherKit 인증 오류: 개발자 계정 설정을 확인하세요")
                    print("TeamID, 인증서, Entitlements 설정이 올바른지 확인하세요")
                    print("https://developer.apple.com/account/resources/identifiers/list/weatherKitService에서 WeatherKit 서비스가 활성화되어 있는지 확인하세요")
                    
                    return Weather(
                        condition: "Unknown",
                        temperature: 20.0,
                        humidity: 50,
                        location: locationName ?? "Unknown Location",
                        date: Date()
                    )
                }
                
                print("오류 사용자 정보: \(nsError.userInfo)")
            }
            
            throw WeatherError.weatherKitFetchFailed
        }
    }
    
    func saveWeatherToBackend(weather: Weather) async throws -> WeatherDataResponse {
        let request = WeatherDataRequest(from: weather)
        
        return try await apiService.request(
            endpoint: "weather",
            method: .post,
            parameters: try request.asDictionary(),
            requiresAuth: true
        )
    }
    
    func fetchWeatherFromBackend(startDate: Date, endDate: Date) async throws -> [WeatherDataResponse] {
        let dateFormatter = ISO8601DateFormatter()
        dateFormatter.formatOptions = [.withInternetDateTime]
        
        let parameters: [String: Any] = [
            "startDate": dateFormatter.string(from: startDate),
            "endDate": dateFormatter.string(from: endDate)
        ]
        
        return try await apiService.request(
            endpoint: "weather",
            method: .get,
            parameters: parameters,
            requiresAuth: true
        )
    }
    
    func fetchWeatherById(id: String) async throws -> WeatherDataResponse {
        return try await apiService.request(
            endpoint: "weather/\(id)",
            method: .get,
            requiresAuth: true
        )
    }
    
    private func getCurrentLocation() async -> CLLocation? {
        return await withCheckedContinuation { continuation in
            self.locationManager.requestWhenInUseAuthorization()
            
            if let location = self.locationManager.location {
                continuation.resume(returning: location)
            } else {
                continuation.resume(returning: nil)
            }
        }
    }
    
    private func getLocationName(for location: CLLocation) async -> String? {
        return await withCheckedContinuation { continuation in
            let geocoder = CLGeocoder()
            geocoder.reverseGeocodeLocation(location) { placemarks, error in
                if let error = error {
                    print("Geocoding error: \(error.localizedDescription)")
                    continuation.resume(returning: nil)
                    return
                }
                
                if let placemark = placemarks?.first {
                    let locality = placemark.locality ?? ""
                    let administrativeArea = placemark.administrativeArea ?? ""
                    let locationName = [locality, administrativeArea].filter { !$0.isEmpty }.joined(separator: ", ")
                    continuation.resume(returning: locationName.isEmpty ? nil : locationName)
                } else {
                    continuation.resume(returning: nil)
                }
            }
        }
    }
}

enum WeatherError: Error {
    case locationNotAvailable
    case weatherKitFetchFailed
    case invalidURL
    case invalidResponse
    case decodingFailed
} 
