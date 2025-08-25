package com.friends.api.model.dto;

import java.util.List;
import java.util.Map;
import com.friends.api.model.enums.MoodType;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;

/**
 * 감정 분석 데이터를 담는 DTO 클래스
 */
@Getter
@NoArgsConstructor
@AllArgsConstructor
public class InsightDataDto {
    private int streakDays;
    private double happinessPercentage;
    private MoodType mostFrequentMood;
    private String mostCommonWeather;
    private Double averageTemperature;
    private Map<String, Double> activityCorrelations;
    private Map<MoodType, List<String>> commonActivitiesByMood;
}
