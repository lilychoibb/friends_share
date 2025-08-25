## 주요 파일 및 역할

### 앱 기반
- `MoodApp.swift`: 앱의 메인 진입점
- `ContentView.swift`: 앱의 기본 내비게이션 구조

### 모델 (Models)
- `User.swift`: 사용자 정보 모델
- `Mood.swift`: 감정 기록 모델 (감정 타입, 메모, 날짜, 활동 등)

### 뷰모델 (ViewModels)
- `UserViewModel.swift`: 사용자 인증 및 데이터 관리
- `MoodViewModel.swift`: 감정 데이터 기록, 조회, 분석
- `WeatherViewModel.swift`: 날씨 API 통신 및 데이터 관리

### 뷰 (Views)

#### 인증 (Auth)
- `AuthView.swift`: 로그인/회원가입 뷰

#### 홈 (Home)
- `HomeView.swift`: 메인 화면, 날씨, AI 분석, 오늘의 기분, 빠른 기록 링크 제공

#### 감정 기록 (Mood)
- `MoodRecordView.swift`: 오늘의 기분 기록 화면

#### 감정 통계 (Emotion)
- `EmotionDataView.swift`: 감정 분포, 타임라인, 활동별 상관관계 분석 제공

#### 프로필 (Profile)
- `ProfileView.swift`: 사용자 프로필, 통계, 설정

## 데이터 흐름

1. `UserViewModel`에서 사용자 인증 관리
2. 인증 성공 시 `ContentView`에서 `MainTabView` 표시
3. `MoodViewModel`에서 감정 데이터 처리 및 분석
4. `WeatherViewModel`에서 현재 위치 기반 날씨 정보 제공
5. 각 View에서 필요한 ViewModel 사용하여 데이터 표시 및 갱신

