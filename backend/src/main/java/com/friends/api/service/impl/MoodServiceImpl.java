package com.friends.api.service.impl;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import com.friends.api.dto.mood.MoodListResponse;
import com.friends.api.dto.mood.MoodRequest;
import com.friends.api.dto.mood.MoodResponse;
import com.friends.api.dto.mood.MoodTypeCount;
import com.friends.api.exception.BadRequestException;
import com.friends.api.exception.ForbiddenException;
import com.friends.api.exception.ResourceNotFoundException;
import com.friends.api.model.Mood;
import com.friends.api.model.User;
import com.friends.api.model.dto.InsightDataDto;
import com.friends.api.model.enums.MoodType;
import com.friends.api.repository.MoodRepository;
import com.friends.api.service.AiService;
import com.friends.api.service.MoodAnalysisService;
import com.friends.api.service.MoodService;
import com.friends.api.service.mood.MoodTypeStats;
import com.friends.api.util.DateRange;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class MoodServiceImpl implements MoodService {

    private static final String MOOD_ALREADY_EXISTS_CODE = "MOOD_ALREADY_EXISTS";
    private static final String INVALID_MOOD_TYPE_CODE = "INVALID_MOOD_TYPE";

    @Value("${openai.api.key}")
    private String openAiApiKey;
    private final MoodRepository moodRepository;
    private final AiService aiService;
    private final MoodAnalysisService moodAnalysisService;
    private static final Logger log = LoggerFactory.getLogger(MoodServiceImpl.class);

    @Override
    @Transactional
    public MoodResponse createMood(User user, MoodRequest moodRequest) {
        MoodType moodType = validateAndParseMoodType(moodRequest.getType());
        Instant moodDate = determineMoodDate(moodRequest.getDate());
        checkExistingMoodForDate(user, moodDate);
        Mood mood = Mood.fromRequest(user, moodType, moodRequest, moodDate);
        Mood savedMood = moodRepository.save(mood);
        // 분석 생성은 별도로 처리하여 실패해도 mood 저장에는 영향을 주지 않음
        try {
            moodAnalysisService.generateAndSaveMoodAnalysis(user, null, null);
        } catch (Exception e) {
            // 분석 생성에 실패해도 로그만 남기고 mood 저장은 성공으로 처리
            log.warn("감정 분석 생성 중 오류 발생, 사용자 ID: {}, 오류: {}", user.getId(), e.getMessage());
        }
        return MoodResponse.fromMood(savedMood);
    }

    private MoodType validateAndParseMoodType(String typeStr) {
        try {
            return MoodType.fromString(typeStr);
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("유효하지 않은 감정 유형입니다: " + typeStr, INVALID_MOOD_TYPE_CODE);
        }
    }

    private Instant determineMoodDate(Instant requestDate) {
        if (requestDate != null) {
            return requestDate;
        }
        return Instant.now();
    }

    private void checkExistingMoodForDate(User user, Instant moodDate) {
        DateRange dateRange = DateRange.of("daily", moodDate);

        if (moodRepository.existsByUserAndDateBetween(user, dateRange.getStartDate(), dateRange.getEndDate())) {
            throw new BadRequestException("이 날짜에 대한 감정이 이미 존재합니다", MOOD_ALREADY_EXISTS_CODE);
        }
    }

    @Override
    public MoodResponse getMoodById(User user, String moodId) {
        Mood mood = getMoodByIdAndCheckOwnership(user, moodId);
        return MoodResponse.fromMood(mood);
    }

    @Override
    public MoodResponse getTodayMood(User user) {
        Instant now = Instant.now();
        DateRange today = DateRange.of("daily", now);
        Mood mood = findMoodForDateRange(user, today);

        return MoodResponse.fromMood(mood);
    }

    private Mood findMoodForDateRange(User user, DateRange dateRange) {
        return moodRepository.findByUserAndDateBetween(user, dateRange.getStartDate(), dateRange.getEndDate())
                .orElseThrow(() -> new ResourceNotFoundException("오늘의 감정을 찾을 수 없습니다"));
    }

    @Override
    public MoodListResponse getMoods(User user, Instant startDate, Instant endDate, int page, int limit) {
        Pageable pageable = createPageable(page, limit);
        Page<Mood> moodPage = findMoodsByDateRange(user, startDate, endDate, pageable);
        List<MoodResponse> moodResponses = mapToMoodResponseList(moodPage.getContent());

        return MoodListResponse.fromPageAndParams(moodResponses, moodPage, page, limit);
    }

    private Pageable createPageable(int page, int limit) {
        return PageRequest.of(page - 1, limit);
    }

    private Page<Mood> findMoodsByDateRange(User user, Instant startDate, Instant endDate, Pageable pageable) {
        return moodRepository.findByUserAndDateBetweenOrderByDateDesc(user, startDate, endDate, pageable);
    }

    private List<MoodResponse> mapToMoodResponseList(List<Mood> moods) {
        return moods.stream()
                .map(MoodResponse::fromMood)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public MoodResponse updateMood(User user, String moodId, MoodRequest moodRequest) {
        Mood mood = getMoodByIdAndCheckOwnership(user, moodId);
        updateMoodFromRequest(mood, moodRequest);
        Mood updatedMood = moodRepository.save(mood);

        return MoodResponse.fromMood(updatedMood);
    }

    private void updateMoodFromRequest(Mood mood, MoodRequest moodRequest) {
        updateMoodTypeIfProvided(mood, moodRequest.getType());
        updateMoodNoteIfProvided(mood, moodRequest.getNote());
        updateMoodActivitiesIfProvided(mood, moodRequest.getActivities());
    }

    private void updateMoodTypeIfProvided(Mood mood, String typeStr) {
        if (typeStr != null) {
            MoodType moodType = parseMoodType(typeStr);
            mood.setType(moodType);
        }
    }

    private MoodType parseMoodType(String typeStr) {
        try {
            return MoodType.fromString(typeStr);
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("유효하지 않은 감정 유형입니다: " + typeStr, INVALID_MOOD_TYPE_CODE);
        }
    }

    private void updateMoodNoteIfProvided(Mood mood, String note) {
        if (note != null) {
            mood.setNote(note);
        }
    }

    private void updateMoodActivitiesIfProvided(Mood mood, List<String> activities) {
        if (activities != null) {
            mood.setActivities(activities);
        }
    }

    @Override
    @Transactional
    public void deleteMood(User user, String moodId) {
        Mood mood = getMoodByIdAndCheckOwnership(user, moodId);
        moodRepository.delete(mood);
    }

    @Override
    public Map<String, Object> getMoodAnalysis(User user, Instant startDate, Instant endDate) {
        DateRange dateRange = DateRange.of(startDate, endDate);
        List<MoodTypeCount> moodCounts = findMoodTypeCountsInRange(user, dateRange);

        if (moodCounts.isEmpty()) {
            return createEmptyAnalysis();
        }

        return createMoodAnalysis(user, moodCounts);
    }

    private List<MoodTypeCount> findMoodTypeCountsInRange(User user, DateRange dateRange) {
        return moodRepository.findMoodTypeCountsByUserAndDateBetween(
                user, dateRange.getStartDate(), dateRange.getEndDate());
    }

    private Map<String, Object> createEmptyAnalysis() {
        Map<String, Object> analysis = new HashMap<>();
        analysis.put("mostFrequentMood", null);
        analysis.put("happinessPercentage", 0.0);
        analysis.put("streakDays", 0);
        analysis.put("totalCount", 0L);
        analysis.put("analysisText", "분석을 위한 감정 데이터가 없습니다. 인사이트를 보려면 감정을 기록해보세요!");

        return analysis;
    }

    private Map<String, Object> createMoodAnalysis(User user, List<MoodTypeCount> moodCounts) {
        Map<String, Object> analysis = new HashMap<>();
        MoodTypeStats stats = MoodTypeStats.fromMoodTypeCounts(moodCounts);

        populateBasicStats(analysis, stats);
        addStreakInfo(analysis, user);
        addAnalysisText(analysis);

        return analysis;
    }

    private void populateBasicStats(Map<String, Object> analysis, MoodTypeStats stats) {
        MoodType mostFrequentMood = stats.getPrimaryMood();
        analysis.put("mostFrequentMood", mostFrequentMood.toString());
        analysis.put("happinessPercentage", stats.getHappinessPercentage());
        analysis.put("totalCount", stats.getTotalCount());
    }

    private void addStreakInfo(Map<String, Object> analysis, User user) {
        int streakDays = calculateStreakDays(user);
        analysis.put("streakDays", streakDays);
    }

    private void addAnalysisText(Map<String, Object> analysis) {
        int streakDays = (int) analysis.get("streakDays");
        double happinessPercentage = (double) analysis.get("happinessPercentage");
        String mostFrequentMoodStr = (String) analysis.get("mostFrequentMood");
        MoodType mostFrequentMood = MoodType.fromStringOrDefault(mostFrequentMoodStr, MoodType.NEUTRAL);

        InsightDataDto insightData = new InsightDataDto(
                streakDays,
                happinessPercentage,
                mostFrequentMood,
                null,
                null,
                new HashMap<>(),
                new HashMap<>()
        );

        String analysisText = aiService.generatePersonalizedInsights(insightData);
        analysis.put("analysisText", analysisText);
    }

    @Override
    public Object getMoodStatistics(User user, String period, Instant date) {
        DateRange dateRange = DateRange.of(period, date);
        List<Mood> moods = findMoodsInDateRange(user, dateRange);
        Map<LocalDate, MoodTypeStats> moodsByDay = groupMoodsByDay(moods);

        return createDailyStatistics(moodsByDay);
    }

    private List<Mood> findMoodsInDateRange(User user, DateRange dateRange) {
        return moodRepository.findByUserAndDateBetweenOrderByDateDesc(
                user, dateRange.getStartDate(), dateRange.getEndDate());
    }

    private Map<LocalDate, MoodTypeStats> groupMoodsByDay(List<Mood> moods) {
        Map<LocalDate, Map<MoodType, Long>> groupedByDay = groupMoodsByDateAndType(moods);

        return convertToMoodTypeStats(groupedByDay);
    }

    private Map<LocalDate, Map<MoodType, Long>> groupMoodsByDateAndType(List<Mood> moods) {
        return moods.stream()
                .collect(Collectors.groupingBy(
                        mood -> LocalDateTime.ofInstant(mood.getDate(), ZoneId.systemDefault()).toLocalDate(),
                        Collectors.groupingBy(Mood::getType, Collectors.counting())
                ));
    }

    private Map<LocalDate, MoodTypeStats> convertToMoodTypeStats(Map<LocalDate, Map<MoodType, Long>> groupedByDay) {
        Map<LocalDate, MoodTypeStats> result = new HashMap<>();
        groupedByDay.forEach((date, counts) -> {
            result.put(date, new MoodTypeStats(counts));
        });

        return result;
    }

    private List<Map<String, Object>> createDailyStatistics(Map<LocalDate, MoodTypeStats> moodsByDay) {
        List<Map<String, Object>> result = new ArrayList<>();
        moodsByDay.forEach((day, stats) -> {
            Map<String, Object> dayStats = createDayStatistics(day, stats);
            result.add(dayStats);
        });

        return result;
    }

    private Map<String, Object> createDayStatistics(LocalDate day, MoodTypeStats stats) {
        Map<String, Object> dayStats = new HashMap<>();
        dayStats.put("date", day.atStartOfDay(ZoneId.systemDefault()).toInstant());
        dayStats.put("moodCounts", stats.toStringMap());

        MoodType primaryMood = stats.getPrimaryMood();
        dayStats.put("primaryMood", primaryMood != null ? primaryMood.toString() : null);

        return dayStats;
    }

    private Mood getMoodByIdAndCheckOwnership(User user, String moodId) {
        UUID id = parseUuidFromString(moodId);
        Mood mood = findMoodById(id, moodId);
        validateMoodOwnership(user, mood);

        return mood;
    }

    private UUID parseUuidFromString(String moodId) {
        try {
            return UUID.fromString(moodId);
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("유효하지 않은 감정 ID 형식입니다");
        }
    }

    private Mood findMoodById(UUID id, String moodId) {
        return moodRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("감정", "id", moodId));
    }

    private void validateMoodOwnership(User user, Mood mood) {
        if (!mood.isOwnedBy(user)) {
            throw new ForbiddenException("이 감정에 접근할 권한이 없습니다");
        }
    }

    private int calculateStreakDays(User user) {
        int streak = 0;
        Instant currentDate = Instant.now();

        while (hasMoodForDate(user, currentDate)) {
            streak++;
            currentDate = moveToYesterday(currentDate);
        }

        return streak;
    }

    private boolean hasMoodForDate(User user, Instant date) {
        DateRange dayRange = DateRange.of("daily", date);
        return moodRepository.existsByUserAndDateBetween(
                user, dayRange.getStartDate(), dayRange.getEndDate());
    }

    private Instant moveToYesterday(Instant date) {
        return date.minus(Duration.ofDays(1));
    }
}
