package com.friends.api.controller;

import java.time.Instant;
import com.friends.api.common.ApiResponse;
import com.friends.api.dto.mood.MoodAnalysisResponse;
import com.friends.api.security.CurrentUser;
import com.friends.api.security.UserPrincipal;
import com.friends.api.service.MoodAnalysisService;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/mood-analysis")
@RequiredArgsConstructor
public class MoodAnalysisController {

    private final MoodAnalysisService moodAnalysisService;

    /**
     * 사용자의 감정 분석을 반환합니다.
     * 날짜 범위가 지정되지 않은 경우 최근 30일의 데이터를 분석합니다.
     * 
     * @param userPrincipal 현재 인증된 사용자
     * @param startDate     분석 시작 날짜 (선택 사항)
     * @param endDate       분석 종료 날짜 (선택 사항)
     * @return 개인화된 감정 분석 결과
     */
    @GetMapping
    public ResponseEntity<ApiResponse<MoodAnalysisResponse>> getMoodAnalysis(
            @CurrentUser UserPrincipal userPrincipal,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant startDate,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant endDate) {
            
        MoodAnalysisResponse analysisResponse = moodAnalysisService.getMoodAnalysis(
                userPrincipal.getUser(), startDate, endDate);
        
        return ResponseEntity.ok(ApiResponse.success(analysisResponse));
    }
}
