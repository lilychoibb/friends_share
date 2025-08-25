package com.friends.api.service;

import com.friends.api.dto.mood.MoodAnalysisResponse;
import com.friends.api.model.User;

import java.time.Instant;

public interface MoodAnalysisService {
    /**
     * 사용자의 감정 분석을 생성하고 저장합니다.
     *
     * @param user      사용자
     * @param startDate 시작 날짜 (null일 경우 기본값 적용)
     * @param endDate   종료 날짜 (null일 경우 기본값 적용)
     * @return 생성된 감정 분석
     */
    MoodAnalysisResponse generateAndSaveMoodAnalysis(User user, Instant startDate, Instant endDate);
    
    /**
     * 사용자의 최근 감정 분석을 가져옵니다.
     * 오늘 생성된 분석이 없을 경우 새로 생성합니다.
     *
     * @param user      사용자
     * @param startDate 시작 날짜 (null일 경우 기본값 적용)
     * @param endDate   종료 날짜 (null일 경우 기본값 적용)
     * @return 감정 분석
     */
    MoodAnalysisResponse getMoodAnalysis(User user, Instant startDate, Instant endDate);
    
    /**
     * 모든 사용자의 감정 분석을 생성하고 저장합니다.
     * 스케줄러에 의해 호출됩니다.
     */
    void generateAllUsersAnalysis();
}
