import Foundation
import Combine

@MainActor
class UserViewModel: ObservableObject {
    @Published var currentUser: User?
    @Published var isLoggedIn: Bool = false
    @Published var authError: String?
    @Published var isLoading: Bool = false
    
    private let authService = AuthService.shared
    
    func signIn(email: String, password: String) {
        isLoading = true
        authError = nil
        
        Task {
            do {
                let user = try await authService.signIn(email: email, password: password)
                
                await MainActor.run {
                    self.currentUser = user
                    self.isLoggedIn = true
                    self.authError = nil
                    self.isLoading = false
                }
            } catch {
                await MainActor.run {
                    self.handleAuthError(error)
                    self.isLoading = false
                }
            }
        }
    }
    
    func signUp(username: String, email: String, password: String, completion: @escaping (Bool) -> Void) {
        isLoading = true
        authError = nil
        
        Task {
            do {
                let user = try await authService.signUp(username: username, email: email, password: password)
                
                await MainActor.run {
                    self.currentUser = user
                    self.isLoggedIn = true
                    self.authError = nil
                    self.isLoading = false
                    completion(true)
                }
            } catch {
                await MainActor.run {
                    self.handleAuthError(error)
                    self.isLoading = false
                    completion(false)
                }
            }
        }
    }
    
    func signOut() {
        Task {
            do {
                try await authService.signOut()
                
                await MainActor.run {
                    self.currentUser = nil
                    self.isLoggedIn = false
                }
            } catch {
                print("로그아웃 중 오류 발생: \(error)")
                
                await MainActor.run {
                    self.currentUser = nil
                    self.isLoggedIn = false
                }
            }
        }
    }
    
    func loadCurrentUser() {
        Task {
            do {
                let user = try await authService.fetchCurrentUser()
                
                await MainActor.run {
                    self.currentUser = user
                    self.isLoggedIn = true
                }
            } catch {
                if let apiError = error as? APIError, apiError == .notAuthenticated {
                    await MainActor.run {
                        self.currentUser = nil
                        self.isLoggedIn = false
                    }
                }
            }
        }
    }
    
    private func handleAuthError(_ error: Error) {
        if let apiError = error as? APIError {
            switch apiError {
            case .serverError(let statusCode, let message, let code):
                self.authError = message
                print("🔴 서버 에러: 상태 코드=\(statusCode), 메시지=\(message), 코드=\(code)")
                
                if code.lowercased() == "username_already_exists" {
                    print("📝 사용자 이름 중복 에러: 이미 사용 중인 사용자 이름입니다.")
                } else if code.lowercased() == "email_already_exists" {
                    print("📝 이메일 중복 에러: 이미 사용 중인 이메일입니다.")
                } else if code.lowercased() == "username_too_short" {
                    print("📝 사용자 이름 길이 에러: 사용자 이름은 최소 1자 이상이어야 합니다.")
                }
            case .notAuthenticated:
                self.authError = "인증에 실패했습니다. 이메일과 비밀번호를 확인해주세요."
                print("🔴 인증 에러: 인증에 실패했습니다")
            default:
                self.authError = apiError.message
                print("🔴 기타 에러: \(apiError.message)")
            }
        } else {
            self.authError = "오류가 발생했습니다. 다시 시도해주세요."
            print("🔴 알 수 없는 에러: \(error.localizedDescription)")
        }
    }
    
    func loadSavedUser() {
        loadCurrentUser()
    }
    
    func deleteAccount(password: String, completion: @escaping (Bool, String?) -> Void) {
        isLoading = true
        authError = nil
        
        Task {
            do {
                try await authService.deleteAccount(password: password)
                
                await MainActor.run {
                    self.currentUser = nil
                    self.isLoggedIn = false
                    self.isLoading = false
                    completion(true, nil)
                }
            } catch {
                await MainActor.run {
                    self.handleAuthError(error)
                    self.isLoading = false
                    completion(false, self.authError)
                }
            }
        }
    }
    
    init() {
        loadSavedUser()
    }
} 
