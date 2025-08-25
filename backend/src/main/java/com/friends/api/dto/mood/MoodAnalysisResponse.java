package com.friends.api.dto.mood;

import java.time.Instant;
import com.friends.api.model.MoodAnalysis;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class MoodAnalysisResponse {

    private static final String EMPTY_ANALYSIS_TEXT = "분석을 위한 감정 데이터가 없습니다. 인사이트를 보려면 감정을 기록해보세요!";
    private static final double DEFAULT_HAPPINESS_PERCENTAGE = 0.0;
    private static final int DEFAULT_STREAK_DAYS = 0;
    private static final long DEFAULT_TOTAL_COUNT = 0L;

    private String mostFrequentMood;
    private Double happinessPercentage;
    private Integer streakDays;
    private Long totalCount;
    private String mostCommonWeather;
    private Double averageTemperature;
    private String analysisText;
    private Instant analysisDate;

    public static MoodAnalysisResponse fromEntity(MoodAnalysis moodAnalysis) {
        String mostFrequentMoodStr = null;
        if (moodAnalysis.getMostFrequentMood() != null) {
            // enum을 소문자로 변환하여 프론트엔드 호환성 유지
            mostFrequentMoodStr = moodAnalysis.getMostFrequentMood().toClientString();
        }
        
        return MoodAnalysisResponse.builder()
                .mostFrequentMood(mostFrequentMoodStr)
                .happinessPercentage(moodAnalysis.getHappinessPercentage())
                .streakDays(moodAnalysis.getStreakDays())
                .totalCount(moodAnalysis.getTotalCount())
                .mostCommonWeather(moodAnalysis.getMostCommonWeather())
                .averageTemperature(moodAnalysis.getAverageTemperature())
                .analysisText(moodAnalysis.getAnalysisText())
                .analysisDate(moodAnalysis.getAnalysisDate())
                .build();
    }

    public static MoodAnalysisResponse createEmpty() {
        return MoodAnalysisResponse.builder()
                .mostFrequentMood(null)
                .happinessPercentage(DEFAULT_HAPPINESS_PERCENTAGE)
                .streakDays(DEFAULT_STREAK_DAYS)
                .totalCount(DEFAULT_TOTAL_COUNT)
                .mostCommonWeather(null)
                .averageTemperature(null)
                .analysisText(EMPTY_ANALYSIS_TEXT)
                .analysisDate(Instant.now())
                .build();
    }
}
