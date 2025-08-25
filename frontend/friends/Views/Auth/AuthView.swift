import SwiftUI
import UIKit

struct AuthView: View {
    @State private var isSignIn = true
    @EnvironmentObject private var userViewModel: UserViewModel
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        ScrollView {
            VStack {
                VStack(spacing: 10) {
                    ZStack {
                        Circle()
                            .fill(Color(hex: "FFCED3"))
                            .frame(width: 80, height: 80)
                        
                        Circle()
                            .fill(Color.white)
                            .frame(width: 6, height: 6)
                            .offset(x: -12, y: -5)
                        
                        Circle()
                            .fill(Color.white)
                            .frame(width: 6, height: 6)
                            .offset(x: 12, y: -5)
                        
                        Path { path in
                            path.move(to: CGPoint(x: 30, y: 45))
                            path.addQuadCurve(
                                to: CGPoint(x: 50, y: 45),
                                control: CGPoint(x: 40, y: 55)
                            )
                        }
                        .stroke(Color.white, lineWidth: 3)
                    }
                    .frame(width: 80, height: 80)
                    
                    Text("프렌즈")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("나를 기록하고 이해하는 AI 라이프 케어")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .padding(.bottom, 40)
                
                if isSignIn {
                    SignInView(dismissAction: { presentationMode.wrappedValue.dismiss() })
                } else {
                    SignUpView(dismissAction: { presentationMode.wrappedValue.dismiss() })
                }
                
                Button(action: {
                    withAnimation {
                        isSignIn.toggle()
                    }
                }) {
                    Text(isSignIn ? "계정이 없으신가요? 회원가입" : "이미 계정이 있으신가요? 로그인")
                        .foregroundColor(.blue)
                        .padding(.top, 20)
                }
                
                Spacer().frame(height: 50)
            }
            .padding(.horizontal, 30)
            .padding(.top, 50)
        }
        .hideKeyboardWhenTappedAround()
        .onChange(of: userViewModel.isLoggedIn) { isLoggedIn in
            if isLoggedIn {
                presentationMode.wrappedValue.dismiss()
            }
        }
        .navigationBarBackButtonHidden(false)
    }
}

struct SignInView: View {
    @State private var email = ""
    @State private var password = ""
    @EnvironmentObject private var userViewModel: UserViewModel
    var dismissAction: () -> Void
    @State private var emailEdited = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("로그인")
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color(.systemGray6))
                    .cornerRadius(8)
                
                TextField("이메일", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding(.vertical, 15)
                    .padding(.horizontal, 15)
            }
            .frame(height: 50)
            .contentShape(Rectangle())
            .onChange(of: email) { _ in
                emailEdited = true
            }
            
            ZStack {
                Rectangle()
                    .fill(Color(.systemGray6))
                    .cornerRadius(8)
                
                NoSuggestionSecureField(text: $password, placeholder: "비밀번호")
                    .padding(.vertical, 15)
            }
            .frame(height: 50)
            .contentShape(Rectangle())
            
            if let error = userViewModel.authError, !email.isEmpty, !password.isEmpty {
                Text("올바르지 않은 아이디 또는 비밀번호입니다.")
                    .foregroundColor(.red)
                    .font(.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else if emailEdited && !email.contains("@") {
                Text("유효한 이메일 주소를 입력해주세요.")
                    .foregroundColor(.red)
                    .font(.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            
            Button(action: {
                userViewModel.signIn(email: email, password: password)
            }) {
                Text("로그인")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(email.isEmpty || password.isEmpty ? 
                                Color(hex: "FFE9EA") : // primaryPink
                                Color(hex: "FF7A8A")) // deepPink
                    .cornerRadius(8)
            }
            .disabled(email.isEmpty || password.isEmpty)
        }
    }
}

struct SignUpView: View {
    @State private var username = ""
    @State private var email = ""
    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var passwordMatch = true
    @State private var errorMessage: String? = nil
    @EnvironmentObject private var userViewModel: UserViewModel
    var dismissAction: () -> Void
    @State private var signUpAttempted = false
    
    private func containsOnlyASCII(_ string: String) -> Bool {
        return string.allSatisfy { $0.isASCII }
    }
    
    private func validateInput() -> Bool {
        if username.isEmpty {
            errorMessage = "이름을 입력해주세요."
            print("회원가입 실패: 이름이 비어 있습니다.")
            return false
        }
        
        if !email.contains("@") || !containsOnlyASCII(email) {
            errorMessage = "유효한 이메일 주소를 입력해주세요 (영문, 숫자, 특수문자만 사용)."
            print("회원가입 실패: 이메일 형식이 올바르지 않습니다.")
            return false
        }
        
        if password != confirmPassword {
            errorMessage = "비밀번호가 일치하지 않습니다."
            print("회원가입 실패: 비밀번호가 일치하지 않습니다.")
            return false
        }

        if password.count < 6 {
            errorMessage = "비밀번호는 최소 6자 이상이어야 합니다."
            print("회원가입 실패: 비밀번호가 너무 짧습니다.")
            return false
        }
        
        errorMessage = nil
        return true
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text("회원가입")
                .font(.title2)
                .fontWeight(.bold)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color(.systemGray6))
                    .cornerRadius(8)
                
                TextField("이름", text: $username)
                    .padding(.vertical, 15)
                    .padding(.horizontal, 15)
            }
            .frame(height: 50)
            .contentShape(Rectangle())
            .onChange(of: username) { _ in
                if signUpAttempted && !username.isEmpty {
                    errorMessage = nil
                } else if signUpAttempted && username.isEmpty {
                    errorMessage = "이름을 입력해주세요."
                }
            }
            
            ZStack(alignment: .leading) {
                Rectangle()
                    .fill(Color(.systemGray6))
                    .cornerRadius(8)
                
                TextField("이메일", text: $email)
                    .keyboardType(.emailAddress)
                    .autocapitalization(.none)
                    .padding(.vertical, 15)
                    .padding(.horizontal, 15)
            }
            .frame(height: 50)
            .contentShape(Rectangle())
            .onChange(of: email) { _ in
                if signUpAttempted {
                    if !email.contains("@") || !containsOnlyASCII(email) {
                        errorMessage = "유효한 이메일 주소를 입력해주세요 (영문, 숫자, 특수문자만 사용)."
                    } else {
                        errorMessage = nil
                    }
                }
            }
            
            ZStack {
                Rectangle()
                    .fill(Color(.systemGray6))
                    .cornerRadius(8)
                
                NoSuggestionSecureField(text: $password, placeholder: "비밀번호")
                    .padding(.vertical, 15)
            }
            .frame(height: 50)
            .contentShape(Rectangle())
            .onChange(of: password) { _ in
                if signUpAttempted {
                    if password.count < 6 {
                        errorMessage = "비밀번호는 최소 6자 이상이어야 합니다."
                    } else if password != confirmPassword {
                        errorMessage = "비밀번호가 일치하지 않습니다."
                    } else {
                        errorMessage = nil
                    }
                }
            }

            Text("비밀번호는 최소 6자 이상이어야 합니다.")
                .font(.caption)
                .foregroundColor(.gray)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            ZStack {
                Rectangle()
                    .fill(Color(.systemGray6))
                    .cornerRadius(8)
                
                NoSuggestionSecureField(text: $confirmPassword, placeholder: "비밀번호 확인")
                    .padding(.vertical, 15)
            }
            .frame(height: 50)
            .contentShape(Rectangle())
            .onChange(of: confirmPassword) { _ in
                if signUpAttempted {
                    if password != confirmPassword {
                        errorMessage = "비밀번호가 일치하지 않습니다."
                    } else {
                        errorMessage = nil
                    }
                }
            }
            
            Button(action: {
                signUpAttempted = true
                
                if validateInput() {
                    userViewModel.signUp(username: username, email: email, password: password) { success in
                    }
                }
            }) {
                Text("회원가입")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty ?
                               Color(hex: "FFE9EA") : // primaryPink
                               Color(hex: "FF7A8A")) // deepPink
                    .cornerRadius(8)
            }
            .disabled(username.isEmpty || email.isEmpty || password.isEmpty || confirmPassword.isEmpty)

            if let clientError = errorMessage, signUpAttempted {
                Text(clientError)
                    .foregroundColor(.red)
                    .font(.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else if signUpAttempted, let serverError = userViewModel.authError {
                Text(serverError)
                    .foregroundColor(.red)
                    .font(.caption)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }
}

struct AuthView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            AuthView()
                .environmentObject(UserViewModel())
        }
    }
} 
