import SwiftUI

struct LoginRequiredView: View {
    @Binding var showAuthView: Bool
    var iconName: String
    var title: String
    var description: String
    
    var body: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: iconName)
                .font(.system(size: 70))
                .foregroundColor(.gray)
            
            Text(title)
                .font(.title3)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
            
            Text(description)
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button(action: {
                showAuthView = true
            }) {
                Text("로그인하기")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(AppColors.deepPink)
                    .cornerRadius(12)
            }
            .padding(.horizontal)
            .padding(.top, 20)
            
            Spacer()
        }
        .padding()
    }
}

struct LoginRequiredView_Previews: PreviewProvider {
    static var previews: some View {
        LoginRequiredView(
            showAuthView: .constant(false),
            iconName: "lock.shield",
            title: "로그인이 필요합니다",
            description: "로그인하여 기능을 사용해보세요"
        )
    }
} 