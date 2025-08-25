import Foundation

struct AuthResponse: Decodable {
    let token: String
    let user: User
}

struct LoginRequest: Encodable {
    let email: String
    let password: String
}

struct RegisterRequest: Encodable {
    let username: String
    let email: String
    let password: String
}

struct PasswordChangeRequest: Encodable {
    let currentPassword: String
    let newPassword: String
}

struct AccountDeleteRequest: Encodable {
    let password: String
}

class AuthService {
    static let shared = AuthService()
    private let apiService = APIService.shared
    
    private init() {}
    
    func signIn(email: String, password: String) async throws -> User {
        let loginRequest = LoginRequest(email: email, password: password)
        
        let parameters = try loginRequest.asDictionary()
        
        let response: ApiResponse<AuthResponse> = try await apiService.request(
            endpoint: "v1/auth/login",
            method: .post,
            parameters: parameters,
            requiresAuth: false
        )
        
        apiService.saveAuthToken(response.data.token)
        
        return response.data.user
    }
    
    func signUp(username: String, email: String, password: String) async throws -> User {
        guard email.allSatisfy({ $0.isASCII }) else {
            throw APIError.serverError(statusCode: 400, message: "이메일은 영문, 숫자, 특수문자만 사용 가능합니다.", code: "INVALID_EMAIL_FORMAT")
        }
        
        let registerRequest = RegisterRequest(username: username, email: email, password: password)
        
        let parameters = try registerRequest.asDictionary()
        
        let response: ApiResponse<AuthResponse> = try await apiService.request(
            endpoint: "v1/auth/register",
            method: .post,
            parameters: parameters,
            requiresAuth: false
        )
        
        apiService.saveAuthToken(response.data.token)
        
        return response.data.user
    }
    
    func signOut() async throws {
        try? await apiService.request(
            endpoint: "v1/auth/logout",
            method: .post,
            parameters: nil
        ) as ApiResponse<EmptyResponse>
        
        apiService.clearAuthToken()
    }
    
    func fetchCurrentUser() async throws -> User {
        let response: ApiResponse<User> = try await apiService.request(endpoint: "v1/auth/me", method: .get)
        return response.data
    }
    
    func changePassword(currentPassword: String, newPassword: String) async throws {
        let passwordRequest = PasswordChangeRequest(currentPassword: currentPassword, newPassword: newPassword)
        
        let parameters = try passwordRequest.asDictionary()
        
        try await apiService.request(
            endpoint: "v1/auth/password",
            method: .put,
            parameters: parameters
        ) as ApiResponse<EmptyResponse>
    }
    
    func deleteAccount(password: String) async throws {
        let deleteRequest = AccountDeleteRequest(password: password)
        
        let parameters = try deleteRequest.asDictionary()
        
        try await apiService.request(
            endpoint: "v1/auth/account",
            method: .delete,
            parameters: parameters
        ) as ApiResponse<EmptyResponse>
        
        apiService.clearAuthToken()
    }
    
    func isAuthenticated() -> Bool {
        return apiService.isAuthenticated()
    }
}
