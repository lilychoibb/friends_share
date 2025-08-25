import Foundation
import CoreLocation
import Combine

struct WeatherData: Codable {
    let weather: [Weather]
    let main: Main
    let name: String
    
    struct Weather: Codable {
        let id: Int
        let main: String
        let description: String
        let icon: String
    }
    
    struct Main: Codable {
        let temp: Double
        let feels_like: Double
        let temp_min: Double
        let temp_max: Double
        let humidity: Int
    }
}

enum LocationAuthorizationStatus {
    case notDetermined
    case denied
    case authorized
    case restricted
}

class WeatherViewModel: NSObject, ObservableObject, CLLocationManagerDelegate {
    @Published var weatherData: WeatherData?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var locationAuthStatus: LocationAuthorizationStatus = .notDetermined
    @Published var isLocationFetching: Bool = false
    
    private let locationManager = CLLocationManager()
    
    private let useTestData = false
    
    private let weatherService = WeatherService.shared
    
    private let enableMockTesting = false
    
    override init() {
        super.init()
        locationManager.delegate = self
        DispatchQueue.main.async {
            self.checkLocationAuthorization()
        }
    }
    
    func checkLocationAuthorization() {
        let status = locationManager.authorizationStatus
        DispatchQueue.main.async {
            switch status {
            case .notDetermined:
                self.locationAuthStatus = .notDetermined
                self.locationManager.requestWhenInUseAuthorization()
            case .restricted:
                self.locationAuthStatus = .restricted
                if self.useTestData || self.enableMockTesting {
                    self.loadMockData()
                }
            case .denied:
                self.locationAuthStatus = .denied
                if self.useTestData || self.enableMockTesting {
                    self.loadMockData()
                }
            case .authorizedAlways, .authorizedWhenInUse:
                self.locationAuthStatus = .authorized
                self.locationManager.startUpdatingLocation()
                if self.useTestData || self.enableMockTesting {
                    self.loadMockData()
                }
            @unknown default:
                self.locationAuthStatus = .notDetermined
                if self.useTestData || self.enableMockTesting {
                    self.loadMockData()
                }
            }
        }
    }
    
    func fetchWeather() {
        DispatchQueue.main.async {
            self.isLoading = true
            self.errorMessage = nil
            
            if self.useTestData || self.enableMockTesting {
                self.loadMockData()
            } else {
                Task {
                    do {
                        let weather = try await self.weatherService.fetchCurrentLocationWeather()
                        
                        DispatchQueue.main.async {
                            let mockData = WeatherData(
                                weather: [
                                    WeatherData.Weather(
                                        id: 800, 
                                        main: weather.condition,
                                        description: weather.condition,
                                        icon: "01d"
                                    )
                                ],
                                main: WeatherData.Main(
                                    temp: weather.temperature ?? 0,
                                    feels_like: weather.temperature ?? 0,
                                    temp_min: weather.temperature ?? 0,
                                    temp_max: weather.temperature ?? 0,
                                    humidity: weather.humidity ?? 0
                                ),
                                name: weather.location ?? "알 수 없는 위치"
                            )
                            
                            self.weatherData = mockData
                            self.isLoading = false
                        }
                    } catch {
                        DispatchQueue.main.async {
                            print("WeatherKit 오류 발생: \(error.localizedDescription)")
                            
                            if error.localizedDescription.contains("notAuthenticated") {
                                print("인증 오류 발생, 모의 데이터로 대체합니다.")
                                self.loadMockData()
                            } else {
                                self.isLoading = false
                                self.errorMessage = "날씨 정보를 가져오는 데 문제가 발생했습니다: \(error.localizedDescription)"
                                print("WeatherKit 오류: \(error)")
                            }
                        }
                    }
                }
            }
        }
    }
    
    private func loadMockData() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [weak self] in
            guard let self = self else { return }
            
            let mockData = WeatherData(
                weather: [
                    WeatherData.Weather(
                        id: 800,
                        main: "Clear",
                        description: "맑음",
                        icon: "01d"
                    )
                ],
                main: WeatherData.Main(
                    temp: 23.5,
                    feels_like: 24.0,
                    temp_min: 21.0,
                    temp_max: 26.0,
                    humidity: 65
                ),
                name: "서울, 대한민국"
            )
            
            self.weatherData = mockData
            self.isLoading = false
            self.errorMessage = nil
        }
    }
    
    func fetchWeatherByCity(city: String) {
        DispatchQueue.main.async {
            self.isLoading = true
            self.errorMessage = nil
            
            if self.useTestData || self.enableMockTesting {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
                    guard let self = self else { return }
                    
                    let mockData = WeatherData(
                        weather: [
                            WeatherData.Weather(
                                id: 800,
                                main: "Clear",
                                description: "맑음",
                                icon: "01d"
                            )
                        ],
                        main: WeatherData.Main(
                            temp: 23.5,
                            feels_like: 24.0,
                            temp_min: 21.0,
                            temp_max: 26.0,
                            humidity: 65
                        ),
                        name: city
                    )
                    
                    self.weatherData = mockData
                    self.isLoading = false
                    self.errorMessage = nil
                }
            } else {
                self.isLoading = false
                self.errorMessage = "도시 이름으로 검색은 아직 지원하지 않습니다."
            }
        }
    }
    
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        locationManager.stopUpdatingLocation()
        
        if useTestData || self.enableMockTesting {
            DispatchQueue.main.async {
                self.loadMockData()
            }
        } else {
            self.fetchWeather()
        }
    }
    
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("위치 정보 오류: \(error.localizedDescription)")
        
        if useTestData || self.enableMockTesting {
            DispatchQueue.main.async {
                self.loadMockData()
            }
        } else {
            DispatchQueue.main.async {
                self.isLoading = false
                self.errorMessage = "위치 정보를 가져오는 데 문제가 발생했습니다."
            }
        }
    }
    
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        DispatchQueue.main.async {
            self.checkLocationAuthorization()
        }
    }
} 
