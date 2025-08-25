package com.friends.api.service;

import com.friends.api.dto.mood.MoodListResponse;
import com.friends.api.dto.mood.MoodRequest;
import com.friends.api.dto.mood.MoodResponse;
import com.friends.api.model.User;

import java.time.Instant;
import java.util.Map;

public interface MoodService {
    MoodResponse createMood(User user, MoodRequest moodRequest);
    MoodResponse getMoodById(User user, String moodId);
    MoodResponse getTodayMood(User user);
    MoodListResponse getMoods(User user, Instant startDate, Instant endDate, int page, int limit);
    MoodResponse updateMood(User user, String moodId, MoodRequest moodRequest);
    void deleteMood(User user, String moodId);
    Map<String, Object> getMoodAnalysis(User user, Instant startDate, Instant endDate);
    Object getMoodStatistics(User user, String period, Instant date);
}
