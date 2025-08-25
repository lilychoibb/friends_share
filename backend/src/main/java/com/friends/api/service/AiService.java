package com.friends.api.service;

import com.friends.api.model.dto.InsightDataDto;
import com.friends.api.model.enums.MoodType;

public interface AiService {
    /**
     * 사용자 데이터를 종합적으로 분석하여 개인화된 통찰을 제공합니다.
     * 무드, 활동, 날씨 등 모든 데이터를 고려하여 사용자 자신에 대한 이해를 돕는 분석을 생성합니다.
     * 
     * @param insightData 분석에 필요한 사용자 데이터를 포함한 DTO
     * @return 개인화된 분석 텍스트
     */
    String generatePersonalizedInsights(InsightDataDto insightData);
}
