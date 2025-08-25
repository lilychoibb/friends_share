import Foundation

enum APIError: Error, Equatable {
    case invalidURL
    case requestFailed(Error)
    case invalidResponse
    case decodingFailed(Error)
    case serverError(statusCode: Int, message: String, code: String = "")
    case noData
    case notAuthenticated
    case unknown
    
    var message: String {
        switch self {
        case .invalidURL:
            return "잘못된 URL입니다."
        case .requestFailed(let error):
            return "요청 실패: \(error.localizedDescription)"
        case .invalidResponse:
            return "서버로부터 유효하지 않은 응답을 받았습니다."
        case .decodingFailed(let error):
            return "데이터 디코딩 실패: \(error.localizedDescription)"
        case .serverError(let statusCode, let message, _):
            return "서버 오류 (상태 코드: \(statusCode)): \(message)"
        case .noData:
            return "데이터가 없습니다."
        case .notAuthenticated:
            return "인증이 필요합니다."
        case .unknown:
            return "알 수 없는 오류가 발생했습니다."
        }
    }
    
    var errorCode: String? {
        switch self {
        case .serverError(_, _, let code):
            return code
        default:
            return nil
        }
    }
    
    static func == (lhs: APIError, rhs: APIError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidURL, .invalidURL),
             (.invalidResponse, .invalidResponse),
             (.noData, .noData),
             (.notAuthenticated, .notAuthenticated),
             (.unknown, .unknown):
            return true
        case (.requestFailed(let lhsError), .requestFailed(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
        case (.decodingFailed(let lhsError), .decodingFailed(let rhsError)):
            return lhsError.localizedDescription == rhsError.localizedDescription
        case (.serverError(let lhsCode, let lhsMessage, let lhsErrorCode),
              .serverError(let rhsCode, let rhsMessage, let rhsErrorCode)):
            return lhsCode == rhsCode && lhsMessage == rhsMessage && lhsErrorCode == rhsErrorCode
        default:
            return false
        }
    }
}

struct ApiResponse<T: Decodable>: Decodable {
    let data: T
    let success: Bool
}

struct ErrorResponse: Decodable {
    let data: String?
    let success: Bool
    let error: ErrorDetail?
    
    struct ErrorDetail: Decodable {
        let code: String
        let details: ErrorDetails?
        
        struct ErrorDetails: Decodable {
            let message: String?
            let code: String?
        }
    }
}

class APIService {
    static let shared = APIService()
    
    #if DEBUG
    private let baseURL: String = {
        #if targetEnvironment(simulator)
        return "http://127.0.0.1:8080"
        #else
        return "http://172.30.1.62:8080"
        #endif
    }()
    #else
    private let baseURL = "https://mind-friends.app"
    #endif
    
    private var authToken: String? {
        return UserDefaults.standard.string(forKey: "authToken")
    }
    
    private lazy var session: URLSession = {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30.0
        configuration.timeoutIntervalForResource = 60.0
        configuration.waitsForConnectivity = true
        return URLSession(configuration: configuration)
    }()
    
    private init() {}
    
    func request<T: Decodable>(endpoint: String, 
                              method: HTTPMethod = .get, 
                              parameters: [String: Any]? = nil, 
                              requiresAuth: Bool = true,
                              retryCount: Int = 3) async throws -> T {
        
        var lastError: Error? = nil
        
        for attempt in 0..<retryCount {
            do {
                return try await performRequest(endpoint: endpoint, method: method, parameters: parameters, requiresAuth: requiresAuth)
            } catch {
                lastError = error
                print("🔄 시도 \(attempt + 1)/\(retryCount) 실패: \(error.localizedDescription)")
                
                if attempt < retryCount - 1 {
                    let delaySeconds = 0.5 * pow(2.0, Double(attempt))
                    try? await Task.sleep(nanoseconds: UInt64(delaySeconds * 1_000_000_000))
                }
            }
        }
        
        throw lastError ?? APIError.unknown
    }
    
    private func performRequest<T: Decodable>(endpoint: String, 
                                            method: HTTPMethod = .get, 
                                            parameters: [String: Any]? = nil, 
                                            requiresAuth: Bool = true) async throws -> T {
        
        guard let url = URL(string: "\(baseURL)/\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
        request.setValue("utf-8", forHTTPHeaderField: "Accept-Charset")
        
        request.timeoutInterval = 30
        
        if requiresAuth {
            guard let token = authToken else {
                throw APIError.notAuthenticated
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let parameters = parameters {
            if method == .get {
                var components = URLComponents(url: url, resolvingAgainstBaseURL: true)!
                components.queryItems = parameters.map { 
                    URLQueryItem(name: $0.key, value: "\($0.value)") 
                }
                request.url = components.url
            } else {
                do {
                    let jsonEncoder = JSONEncoder()
                    if let jsonData = try? JSONSerialization.data(withJSONObject: parameters, options: [.prettyPrinted]) {
                        request.httpBody = jsonData
                    } else {
                        throw APIError.requestFailed(NSError(domain: "APIErrorDomain", code: -1, userInfo: [NSLocalizedDescriptionKey: "JSON 변환 실패"]))
                    }
                } catch {
                    throw APIError.requestFailed(error)
                }
            }
        }
        
        #if DEBUG
        print("🌐 API 요청: \(url.absoluteString)")
        print("📤 메소드: \(method.rawValue)")
        print("📤 헤더: \(request.allHTTPHeaderFields ?? [:])")
        print("📤 파라미터: \(parameters ?? [:])")
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            print("📤 Body: \(bodyString)")
        }
        #endif
        
        do {
            let (data, response) = try await session.data(for: request)
            
            #if DEBUG
            if let responseString = String(data: data, encoding: .utf8) {
                print("📥 응답: \(responseString)")
            }
            #endif
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            print("📥 상태 코드: \(httpResponse.statusCode)")
            
            switch httpResponse.statusCode {
            case 200...299:
                do {
                    let apiResponse = try JSONDecoder().decode(ApiResponse<T>.self, from: data)
                    return apiResponse.data
                } catch {
                    do {
                        return try JSONDecoder().decode(T.self, from: data)
                    } catch {
                        #if DEBUG
                        print("❌ 디코딩 실패: \(error)")
                        if let json = String(data: data, encoding: .utf8) {
                            print("🔍 수신된 JSON: \(json)")
                        }
                        #endif
                        throw APIError.decodingFailed(error)
                    }
                }
            case 401:
                throw APIError.notAuthenticated
            case 400...499:
                do {
                    let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                    let errorCode = errorResponse.error?.code ?? ""
                    let detailedMessage = errorResponse.error?.details?.message ?? "오류가 발생했습니다"
                    
                    print("🔍 상세 에러 정보: 코드=\(errorCode), 메시지=\(detailedMessage)")
                    
                    throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                              message: detailedMessage,
                                              code: errorCode)
                } catch let decodingError as APIError {
                    throw decodingError  // 이미 APIError로 변환된 경우
                } catch {
                    print("❌ 에러 응답 디코딩 실패: \(error)")
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("📥 원본 에러 응답: \(responseString)")
                    }
                    
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let errorInfo = json["error"] as? [String: Any],
                       let details = errorInfo["details"] as? [String: Any],
                       let message = details["message"] as? String {
                        throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                                  message: message,
                                                  code: errorInfo["code"] as? String ?? "")
                    } else {
                        throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                                  message: "클라이언트 오류가 발생했습니다",
                                                  code: "CLIENT_ERROR")
                    }
                }
            case 500...599:
                do {
                    let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                    let errorCode = errorResponse.error?.code ?? ""
                    let detailedMessage = errorResponse.error?.details?.message ?? "오류가 발생했습니다"
                    
                    print("🔍 상세 에러 정보: 코드=\(errorCode), 메시지=\(detailedMessage)")
                    
                    throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                              message: detailedMessage,
                                              code: errorCode)
                } catch let decodingError as APIError {
                    throw decodingError  // 이미 APIError로 변환된 경우
                } catch {
                    print("❌ 에러 응답 디코딩 실패: \(error)")
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("📥 원본 에러 응답: \(responseString)")
                    }
                    throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                              message: "서버 오류가 발생했습니다",
                                              code: "SERVER_ERROR")
                }
            default:
                throw APIError.unknown
            }
        } catch {
            #if DEBUG
            print("❌ 네트워크 오류: \(error.localizedDescription)")
            #endif
            if let urlError = error as? URLError {
                print("❌ URLError 코드: \(urlError.code.rawValue), 설명: \(urlError.localizedDescription)")
                if urlError.code == .timedOut {
                    throw APIError.serverError(statusCode: -1, message: "요청 시간이 초과되었습니다. 네트워크 연결을 확인해주세요.")
                } else if urlError.code == .cannotConnectToHost {
                    throw APIError.serverError(statusCode: -1, message: "서버에 연결할 수 없습니다. 서버가 실행 중인지 확인해주세요.")
                }
            }
            throw error
        }
    }
    
    func requestRaw(endpoint: String, 
                    method: HTTPMethod = .get, 
                    parameters: [String: Any]? = nil, 
                    requiresAuth: Bool = true,
                    retryCount: Int = 3) async throws -> Data {
        
        var lastError: Error? = nil
        
        for attempt in 0..<retryCount {
            do {
                return try await performRequestRaw(endpoint: endpoint, method: method, parameters: parameters, requiresAuth: requiresAuth)
            } catch {
                lastError = error
                print("🔄 시도 \(attempt + 1)/\(retryCount) 실패: \(error.localizedDescription)")
                
                if attempt < retryCount - 1 {
                    let delaySeconds = 0.5 * pow(2.0, Double(attempt))
                    try? await Task.sleep(nanoseconds: UInt64(delaySeconds * 1_000_000_000))
                }
            }
        }
        
        throw lastError ?? APIError.unknown
    }
    
    private func performRequestRaw(endpoint: String, 
                                 method: HTTPMethod = .get, 
                                 parameters: [String: Any]? = nil, 
                                 requiresAuth: Bool = true) async throws -> Data {
        
        guard let url = URL(string: "\(baseURL)/\(endpoint)") else {
            throw APIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json; charset=utf-8", forHTTPHeaderField: "Content-Type")
        request.setValue("utf-8", forHTTPHeaderField: "Accept-Charset")
        
        request.timeoutInterval = 30 // 30초로 설정
        
        if requiresAuth {
            guard let token = authToken else {
                throw APIError.notAuthenticated
            }
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        if let parameters = parameters {
            if method == .get {
                var components = URLComponents(url: url, resolvingAgainstBaseURL: true)!
                components.queryItems = parameters.map { 
                    URLQueryItem(name: $0.key, value: "\($0.value)") 
                }
                request.url = components.url
            } else {
                do {
                    if let jsonData = try? JSONSerialization.data(withJSONObject: parameters, options: [.prettyPrinted]) {
                        request.httpBody = jsonData
                    } else {
                        throw APIError.requestFailed(NSError(domain: "APIErrorDomain", code: -1, userInfo: [NSLocalizedDescriptionKey: "JSON 변환 실패"]))
                    }
                } catch {
                    throw APIError.requestFailed(error)
                }
            }
        }
        
        #if DEBUG
        print("🌐 API 요청(Raw): \(url.absoluteString)")
        print("📤 메소드: \(method.rawValue)")
        print("📤 헤더: \(request.allHTTPHeaderFields ?? [:])")
        print("📤 파라미터: \(parameters ?? [:])")
        if let body = request.httpBody, let bodyString = String(data: body, encoding: .utf8) {
            print("📤 Body: \(bodyString)")
        }
        #endif
        
        do {
            let (data, response) = try await session.data(for: request)
            
            #if DEBUG
            if let responseString = String(data: data, encoding: .utf8) {
                print("📥 원시 응답: \(responseString)")
            }
            #endif
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw APIError.invalidResponse
            }
            
            print("📥 상태 코드: \(httpResponse.statusCode)")
            
            switch httpResponse.statusCode {
            case 200...299:
                return data
            case 401:
                throw APIError.notAuthenticated
            case 400...499:
                do {
                    let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                    let errorCode = errorResponse.error?.code ?? ""
                    let detailedMessage = errorResponse.error?.details?.message ?? "오류가 발생했습니다"
                    
                    print("🔍 상세 에러 정보: 코드=\(errorCode), 메시지=\(detailedMessage)")
                    
                    throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                              message: detailedMessage,
                                              code: errorCode)
                } catch let decodingError as APIError {
                    throw decodingError  // 이미 APIError로 변환된 경우
                } catch {
                    print("❌ 에러 응답 디코딩 실패: \(error)")
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("📥 원본 에러 응답: \(responseString)")
                    }
                    
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let errorInfo = json["error"] as? [String: Any],
                       let details = errorInfo["details"] as? [String: Any],
                       let message = details["message"] as? String {
                        throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                                  message: message,
                                                  code: errorInfo["code"] as? String ?? "")
                    } else {
                        throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                                  message: "서버 오류가 발생했습니다",
                                                  code: "SERVER_ERROR")
                    }
                }
            case 500...599:
                do {
                    let errorResponse = try JSONDecoder().decode(ErrorResponse.self, from: data)
                    let errorCode = errorResponse.error?.code ?? ""
                    let detailedMessage = errorResponse.error?.details?.message ?? "오류가 발생했습니다"
                    
                    print("🔍 상세 에러 정보: 코드=\(errorCode), 메시지=\(detailedMessage)")
                    
                    throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                              message: detailedMessage,
                                              code: errorCode)
                } catch let decodingError as APIError {
                    throw decodingError  // 이미 APIError로 변환된 경우
                } catch {
                    print("❌ 에러 응답 디코딩 실패: \(error)")
                    if let responseString = String(data: data, encoding: .utf8) {
                        print("📥 원본 에러 응답: \(responseString)")
                    }
                    
                    if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                       let errorInfo = json["error"] as? [String: Any],
                       let details = errorInfo["details"] as? [String: Any],
                       let message = details["message"] as? String {
                        throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                                  message: message,
                                                  code: errorInfo["code"] as? String ?? "")
                    } else {
                        throw APIError.serverError(statusCode: httpResponse.statusCode, 
                                                  message: "서버 오류가 발생했습니다",
                                                  code: "SERVER_ERROR")
                    }
                }
            default:
                throw APIError.unknown
            }
        } catch {
            #if DEBUG
            print("❌ 네트워크 오류(Raw): \(error.localizedDescription)")
            #endif
            if let urlError = error as? URLError {
                print("❌ URLError 코드: \(urlError.code.rawValue), 설명: \(urlError.localizedDescription)")
                if urlError.code == .timedOut {
                    throw APIError.serverError(statusCode: -1, message: "요청 시간이 초과되었습니다. 네트워크 연결을 확인해주세요.")
                } else if urlError.code == .cannotConnectToHost {
                    throw APIError.serverError(statusCode: -1, message: "서버에 연결할 수 없습니다. 서버가 실행 중인지 확인해주세요.")
                }
            }
            throw error
        }
    }
    
    func saveAuthToken(_ token: String) {
        UserDefaults.standard.set(token, forKey: "authToken")
    }
    
    func clearAuthToken() {
        UserDefaults.standard.removeObject(forKey: "authToken")
    }
    
    func isAuthenticated() -> Bool {
        return authToken != nil
    }
}

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}

public extension Encodable {
    func asDictionary() throws -> [String: Any] {
        let data = try JSONEncoder().encode(self)
        guard let dictionary = try JSONSerialization.jsonObject(with: data, options: .allowFragments) as? [String: Any] else {
            throw NSError(domain: "EncodableError", code: 0, userInfo: [NSLocalizedDescriptionKey: "Failed to convert Encodable to Dictionary"])
        }
        return dictionary
    }
}

public struct EmptyResponse: Decodable {} 
