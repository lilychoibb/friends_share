package com.friends.api.controller;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;
import com.friends.api.common.ApiResponse;
import com.friends.api.dto.mood.MoodAnalysisResponse;
import com.friends.api.dto.mood.MoodListResponse;
import com.friends.api.dto.mood.MoodRequest;
import com.friends.api.dto.mood.MoodResponse;
import com.friends.api.security.CurrentUser;
import com.friends.api.security.UserPrincipal;
import com.friends.api.service.MoodAnalysisService;
import com.friends.api.service.MoodService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/moods")
@RequiredArgsConstructor
public class MoodController {

    private final MoodService moodService;
    private final MoodAnalysisService moodAnalysisService;

    @PostMapping
    public ResponseEntity<ApiResponse<MoodResponse>> createMood(
            @CurrentUser UserPrincipal userPrincipal,
            @Valid @RequestBody MoodRequest moodRequest
    ) {
        MoodResponse moodResponse = moodService.createMood(userPrincipal.getUser(), moodRequest);

        return ResponseEntity.ok(ApiResponse.success(moodResponse));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<MoodResponse>> getMood(
            @CurrentUser UserPrincipal userPrincipal,
            @PathVariable String id
    ) {
        MoodResponse moodResponse = moodService.getMoodById(userPrincipal.getUser(), id);

        return ResponseEntity.ok(ApiResponse.success(moodResponse));
    }

    @GetMapping("/today")
    public ResponseEntity<ApiResponse<MoodResponse>> getTodayMood(
            @CurrentUser UserPrincipal userPrincipal
    ) {
        MoodResponse moodResponse = moodService.getTodayMood(userPrincipal.getUser());

        return ResponseEntity.ok(ApiResponse.success(moodResponse));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<MoodListResponse>> getMoods(
            @CurrentUser UserPrincipal userPrincipal,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant endDate,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "20") int limit
    ) {
        MoodListResponse moodListResponse = moodService.getMoods(
                userPrincipal.getUser(), startDate, endDate, page, Math.min(limit, 100));

        return ResponseEntity.ok(ApiResponse.success(moodListResponse));
    }

    @PutMapping("/{id}")
    public ResponseEntity<ApiResponse<MoodResponse>> updateMood(
            @CurrentUser UserPrincipal userPrincipal,
            @PathVariable String id,
            @Valid @RequestBody MoodRequest moodRequest
    ) {
        MoodResponse moodResponse = moodService.updateMood(userPrincipal.getUser(), id, moodRequest);

        return ResponseEntity.ok(ApiResponse.success(moodResponse));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<ApiResponse<Map<String, String>>> deleteMood(
            @CurrentUser UserPrincipal userPrincipal,
            @PathVariable String id
    ) {
        moodService.deleteMood(userPrincipal.getUser(), id);

        Map<String, String> response = new HashMap<>();
        response.put("message", "감정 기록 삭제 성공");

        return ResponseEntity.ok(ApiResponse.success(response));
    }

    @GetMapping("/analysis")
    public ResponseEntity<ApiResponse<MoodAnalysisResponse>> getMoodAnalysis(
            @CurrentUser UserPrincipal userPrincipal,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant startDate,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant endDate
    ) {
        MoodAnalysisResponse response = moodAnalysisService.getMoodAnalysis(
                userPrincipal.getUser(), startDate, endDate);

        return ResponseEntity.ok(ApiResponse.success(response));
    }

    @PostMapping("/analysis/refresh")
    public ResponseEntity<ApiResponse<MoodAnalysisResponse>> refreshMoodAnalysis(
            @CurrentUser UserPrincipal userPrincipal,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant startDate,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant endDate
    ) {
        MoodAnalysisResponse response = moodAnalysisService.generateAndSaveMoodAnalysis(
                userPrincipal.getUser(), startDate, endDate);

        return ResponseEntity.ok(ApiResponse.success(response));
    }

    @GetMapping("/stats")
    public ResponseEntity<ApiResponse<Object>> getMoodStatistics(
            @CurrentUser UserPrincipal userPrincipal,
            @RequestParam String period,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant date
    ) {
        Object stats = moodService.getMoodStatistics(userPrincipal.getUser(), period, date);

        return ResponseEntity.ok(ApiResponse.success(stats));
    }
}
