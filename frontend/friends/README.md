# 프렌즈 (Friends)

## 주요 기능

### 1. 감정 기록 (Mood Recording)
- 오늘의 기분을 다양한 이모티콘으로 선택
- 메모와 관련 활동 함께 기록 가능
- 간편한 사용자 인터페이스로 빠르게 기록

### 2. 감정 통계 (Mood Statistics)
- 일정 기간 동안의 감정 변화 그래프
- 활동별 감정 상관관계 분석
- 감정 타임라인 및 분포 차트

### 3. AI 분석 (AI Analysis)
- 감정 데이터를 바탕으로 한 AI 피드백
- 사용자의 감정 패턴 분석
- 기분 개선을 위한 제안

### 4. 메인 화면 (Home)
- 날씨 정보 표시
- AI 분석 한마디
- 오늘의 기분 요약
- 빠른 감정 기록 링크

## 앱 구조

```
MoodApp/
├─ Models/
│  ├─ User.swift            // 사용자 모델
│  ├─ Mood.swift            // 감정 기록 모델
│  
├─ ViewModels/
│  ├─ UserViewModel.swift   // 사용자 인증 및 데이터 관리
│  ├─ MoodViewModel.swift   // 감정 데이터 관리
│  ├─ WeatherViewModel.swift // 날씨 데이터 요청
│  
├─ Views/
│  ├─ Auth/
│  │  ├─ AuthView.swift     // 인증 화면
│  │  
│  ├─ Home/
│  │  ├─ HomeView.swift     // 메인 화면
│  │  
│  ├─ Mood/
│  │  ├─ MoodRecordView.swift // 감정 기록 화면
│  │  
│  ├─ Emotion/
│  │  ├─ EmotionDataView.swift // 감정 통계 화면
│  │  
│  ├─ Profile/
│  │  ├─ ProfileView.swift  // 프로필 화면
│  
├─ MoodApp.swift            // 앱 시작점
├─ ContentView.swift        // 메인 네비게이션 구조
```
