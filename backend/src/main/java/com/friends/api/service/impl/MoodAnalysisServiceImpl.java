package com.friends.api.service.impl;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.stream.Collectors;
import com.friends.api.dto.mood.MoodAnalysisResponse;
import com.friends.api.dto.mood.MoodTypeCount;
import com.friends.api.model.Mood;
import com.friends.api.model.MoodAnalysis;
import com.friends.api.model.User;
import com.friends.api.model.dto.InsightDataDto;
import com.friends.api.model.enums.MoodScore;
import com.friends.api.model.enums.MoodType;
import com.friends.api.repository.MoodAnalysisRepository;
import com.friends.api.repository.MoodRepository;
import com.friends.api.repository.UserRepository;
import com.friends.api.repository.WeatherDataRepository;
import com.friends.api.service.AiService;
import com.friends.api.service.MoodAnalysisService;
import com.friends.api.service.mood.MoodTypeStats;
import com.friends.api.util.DateRange;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Slf4j
@Service
@RequiredArgsConstructor
public class MoodAnalysisServiceImpl implements MoodAnalysisService {

    private static final String SCHEDULED_TASK_CRON = "0 0 3 * * ?"; // 매일 새벽 3시에 실행
    private static final int DEFAULT_DATE_RANGE_DAYS = 30;
    private static final int MIN_ACTIVITY_OCCURRENCE = 3;
    private static final int TOP_ACTIVITIES_COUNT = 3;
    private static final int ZERO_STREAK = 0;
    private static final double ZERO_CORRELATION = 0.0;

    private final MoodRepository moodRepository;
    private final WeatherDataRepository weatherDataRepository;
    private final MoodAnalysisRepository moodAnalysisRepository;
    private final UserRepository userRepository;
    private final AiService aiService;

    @Override
    public MoodAnalysisResponse generateAndSaveMoodAnalysis(User user, Instant startDate, Instant endDate) {
        DateRange dateRange = determineDateRange(startDate, endDate);
        List<MoodTypeCount> moodCounts = getMoodTypeCounts(user, dateRange);

        if (moodCounts.isEmpty()) {
            return MoodAnalysisResponse.createEmpty();
        }

        MoodAnalysis moodAnalysis = createMoodAnalysis(user, moodCounts, dateRange);
        return MoodAnalysisResponse.fromEntity(moodAnalysisRepository.save(moodAnalysis));
    }

    private DateRange determineDateRange(Instant startDate, Instant endDate) {
        if (startDate != null && endDate != null) {
            return DateRange.of(startDate, endDate);
        }

        DateRange defaultRange = getDefaultDateRange();
        Instant start = startDate != null ? startDate : defaultRange.getStartDate();
        Instant end = endDate != null ? endDate : defaultRange.getEndDate();

        return DateRange.of(start, end);
    }

    private DateRange getDefaultDateRange() {
        LocalDate today = LocalDate.now();
        LocalDate startDate = today.minusDays(DEFAULT_DATE_RANGE_DAYS);

        return createDateRange(startDate, today);
    }

    private DateRange createDateRange(LocalDate start, LocalDate end) {
        return DateRange.of(
                toStartOfDayInstant(start),
                toEndOfDayInstant(end)
        );
    }

    private Instant toStartOfDayInstant(LocalDate date) {
        return date.atStartOfDay(ZoneId.systemDefault()).toInstant();
    }

    private Instant toEndOfDayInstant(LocalDate date) {
        return date.atTime(LocalTime.MAX).atZone(ZoneId.systemDefault()).toInstant();
    }

    private List<MoodTypeCount> getMoodTypeCounts(User user, DateRange dateRange) {
        return moodRepository.findMoodTypeCountsByUserAndDateBetween(
                user, dateRange.getStartDate(), dateRange.getEndDate());
    }

    private MoodAnalysis createMoodAnalysis(User user, List<MoodTypeCount> moodCounts, DateRange dateRange) {
        MoodTypeStats stats = MoodTypeStats.fromMoodTypeCounts(moodCounts);
        int streakDays = calculateStreakDays(user);
        String weather = getMostCommonWeather(user, dateRange);
        Double temperature = getAverageTemperature(user, dateRange);

        return buildMoodAnalysisWithDetails(user, stats, streakDays, weather, temperature, dateRange);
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

    private String getMostCommonWeather(User user, DateRange dateRange) {
        try {
            Object[] result = weatherDataRepository.findMostCommonWeatherCondition(
                    user, dateRange.getStartDate(), dateRange.getEndDate());

            return extractWeatherFromResult(result);
        } catch (Exception e) {
            log.warn("날씨 데이터 조회 중 오류 발생, 사용자 ID: {}, 오류: {}", user.getId(), e.getMessage());
            return null;
        }
    }

    private String extractWeatherFromResult(Object[] result) {
        if (result == null || result.length == 0 || result[0] == null) {
            return null;
        }

        return result[0].toString();
    }

    private Double getAverageTemperature(User user, DateRange dateRange) {
        try {
            return weatherDataRepository.findAverageTemperature(
                    user, dateRange.getStartDate(), dateRange.getEndDate());
        } catch (Exception e) {
            log.warn("평균 기온 조회 중 오류 발생, 사용자 ID: {}, 오류: {}", user.getId(), e.getMessage());
            return null;
        }
    }

    private MoodAnalysis buildMoodAnalysisWithDetails(User user, MoodTypeStats stats, int streakDays,
                                                      String weather, Double temperature, DateRange dateRange) {
        Map<String, Double> correlations = calculateActivityMoodCorrelations(user, dateRange);
        Map<MoodType, List<String>> activities = getCommonActivitiesByMood(user, dateRange);
        String analysisText = generateAnalysisText(stats, streakDays, weather, temperature,
                correlations, activities);

        return buildMoodAnalysisEntity(user, stats, streakDays, weather, temperature, analysisText);
    }

    private Map<String, Double> calculateActivityMoodCorrelations(User user, DateRange dateRange) {
        List<Mood> moods = fetchUserMoods(user, dateRange);
        if (moods.isEmpty()) {
            return new HashMap<>();
        }

        Map<String, Integer> activityCounts = countActivities(moods);
        return calculateCorrelationsForFrequentActivities(moods, activityCounts);
    }

    private List<Mood> fetchUserMoods(User user, DateRange dateRange) {
        return moodRepository.findByUserAndDateBetweenOrderByDateDesc(
                user, dateRange.getStartDate(), dateRange.getEndDate());
    }

    private Map<String, Integer> countActivities(List<Mood> moods) {
        Map<String, Integer> counts = new HashMap<>();

        for (Mood mood : moods) {
            addActivitiesFromMood(counts, mood);
        }

        return counts;
    }

    private void addActivitiesFromMood(Map<String, Integer> counts, Mood mood) {
        if (mood.getActivities() != null) {
            for (String activity : mood.getActivities()) {
                counts.put(activity, counts.getOrDefault(activity, 0) + 1);
            }
        }
    }

    private Map<String, Double> calculateCorrelationsForFrequentActivities(
            List<Mood> moods, Map<String, Integer> activityCounts) {
        Map<String, Double> correlations = new HashMap<>();

        for (Map.Entry<String, Integer> entry : activityCounts.entrySet()) {
            addCorrelationIfFrequent(correlations, moods, entry);
        }

        return correlations;
    }

    private void addCorrelationIfFrequent(Map<String, Double> correlations,
                                          List<Mood> moods,
                                          Map.Entry<String, Integer> entry) {
        if (entry.getValue() >= MIN_ACTIVITY_OCCURRENCE) {
            correlations.put(entry.getKey(),
                    calculateMoodCorrelationForActivity(moods, entry.getKey()));
        }
    }

    private double calculateMoodCorrelationForActivity(List<Mood> moods, String activity) {
        List<Mood> withActivity = filterMoodsWithActivity(moods, activity);
        List<Mood> withoutActivity = filterMoodsWithoutActivity(moods, activity);

        if (withActivity.isEmpty() || withoutActivity.isEmpty()) {
            return ZERO_CORRELATION;
        }

        return calculateCorrelationDifference(withActivity, withoutActivity);
    }

    private List<Mood> filterMoodsWithActivity(List<Mood> moods, String activity) {
        return moods.stream()
                .filter(mood -> hasActivity(mood, activity))
                .collect(Collectors.toList());
    }

    private List<Mood> filterMoodsWithoutActivity(List<Mood> moods, String activity) {
        return moods.stream()
                .filter(mood -> !hasActivity(mood, activity))
                .collect(Collectors.toList());
    }

    private boolean hasActivity(Mood mood, String activity) {
        return mood.getActivities() != null && mood.getActivities().contains(activity);
    }

    private double calculateCorrelationDifference(List<Mood> withActivity, List<Mood> withoutActivity) {
        double scoreWithActivity = calculateAverageMoodScore(withActivity);
        double scoreWithoutActivity = calculateAverageMoodScore(withoutActivity);

        return scoreWithActivity - scoreWithoutActivity;
    }

    private double calculateAverageMoodScore(List<Mood> moods) {
        if (moods.isEmpty()) {
            return ZERO_CORRELATION;
        }

        double totalScore = calculateTotalMoodScore(moods);
        return totalScore / moods.size();
    }

    private double calculateTotalMoodScore(List<Mood> moods) {
        return moods.stream()
                .mapToDouble(mood -> getMoodScore(mood.getType()))
                .sum();
    }

    private double getMoodScore(MoodType moodType) {
        return MoodScore.getScoreForMoodType(moodType);
    }

    private Map<MoodType, List<String>> getCommonActivitiesByMood(User user, DateRange dateRange) {
        Map<MoodType, List<String>> result = new HashMap<>();

        for (MoodType moodType : MoodType.values()) {
            addCommonActivitiesForMoodType(result, user, moodType, dateRange);
        }

        return result;
    }

    private void addCommonActivitiesForMoodType(Map<MoodType, List<String>> result,
                                                User user, MoodType moodType, DateRange dateRange) {
        List<String> activities = findCommonActivitiesForMoodType(user, moodType, dateRange);

        if (!activities.isEmpty()) {
            result.put(moodType, activities);
        }
    }

    private List<String> findCommonActivitiesForMoodType(User user, MoodType moodType, DateRange dateRange) {
        try {
            return moodRepository.findCommonActivitiesByUserAndMoodType(
                    user.getId(), moodType.name(), dateRange.getStartDate(), dateRange.getEndDate(), TOP_ACTIVITIES_COUNT);
        } catch (Exception e) {
            log.warn("감정별 활동 조회 중 오류 발생, 사용자 ID: {}, 감정 타입: {}, 오류: {}", 
                    user.getId(), moodType, e.getMessage());
            return new ArrayList<>();
        }
    }

    private String generateAnalysisText(MoodTypeStats stats, int streakDays, String weather,
                                        Double temperature, Map<String, Double> correlations,
                                        Map<MoodType, List<String>> activities) {
        InsightDataDto insightData = createInsightData(stats, streakDays, weather,
                temperature, correlations, activities);
        return aiService.generatePersonalizedInsights(insightData);
    }

    private InsightDataDto createInsightData(MoodTypeStats stats, int streakDays, String weather,
                                             Double temperature, Map<String, Double> correlations,
                                             Map<MoodType, List<String>> activities) {
        return new InsightDataDto(
                streakDays, stats.getHappinessPercentage(), stats.getPrimaryMood(),
                weather, temperature, correlations, activities);
    }

    private MoodAnalysis buildMoodAnalysisEntity(User user, MoodTypeStats stats, int streakDays,
                                                 String weather, Double temperature, String analysisText) {
        return MoodAnalysis.builder()
                .user(user)
                .mostFrequentMood(stats.getPrimaryMood())
                .happinessPercentage(stats.getHappinessPercentage())
                .totalCount(stats.getTotalCount())
                .streakDays(streakDays)
                .mostCommonWeather(weather)
                .averageTemperature(temperature)
                .analysisText(analysisText)
                .analysisDate(Instant.now())
                .build();
    }

    @Override
    @Transactional
    public MoodAnalysisResponse getMoodAnalysis(User user, Instant startDate, Instant endDate) {
        Optional<MoodAnalysis> todayAnalysis = findTodayAnalysis(user, getTodayDateRange());

        if (todayAnalysis.isPresent()) {
            return MoodAnalysisResponse.fromEntity(todayAnalysis.get());
        }

        return generateAndSaveMoodAnalysis(user, startDate, endDate);
    }

    private DateRange getTodayDateRange() {
        LocalDate today = LocalDate.now();
        return createDateRange(today, today);
    }

    private Optional<MoodAnalysis> findTodayAnalysis(User user, DateRange todayRange) {
        return moodAnalysisRepository.findFirstByUserAndAnalysisDateBetweenOrderByAnalysisDateDesc(
                user, todayRange.getStartDate(), todayRange.getEndDate());
    }

    @Override
    public void generateAllUsersAnalysis() {
        log.info("시작: 모든 사용자를 위한 감정 분석 생성");

        try {
            processDailyAnalysisForUsers(userRepository.findAll());
            log.info("완료: 모든 사용자를 위한 감정 분석 생성");
        } catch (Exception e) {
            log.error("모든 사용자 감정 분석 작업 중 오류 발생: {}", e.getMessage());
        }
    }

    @Scheduled(cron = SCHEDULED_TASK_CRON)
    @Transactional
    public void generateDailyAnalysisForAllUsers() {
        log.info("시작: 일일 자동 감정 분석 생성");
        try {
            List<User> users = userRepository.findAll();
            processDailyAnalysisForUsersWithCheck(users);
            log.info("완료: 일일 자동 감정 분석 생성");
        } catch (Exception e) {
            log.error("일일 자동 감정 분석 작업 중 오류 발생: {}", e.getMessage());
        }
    }

    private void processDailyAnalysisForUsersWithCheck(List<User> users) {
        DateRange todayRange = getTodayDateRange();
        for (User user : users) {
            try {
                // 오늘 이미 분석된 경우 건너뜀
                Optional<MoodAnalysis> todayAnalysis = findTodayAnalysis(user, todayRange);
                if (todayAnalysis.isPresent()) {
                    log.info("사용자 ID {}는 이미 오늘 감정 분석이 생성되었습니다. 건너뜁니다.", user.getId());
                    continue;
                }
                
                generateAndSaveMoodAnalysis(user, null, null);
                log.info("사용자 ID {}를 위한 감정 분석이 생성되었습니다.", user.getId());
            } catch (Exception e) {
                log.error("사용자 ID {}의 감정 분석 생성 중 오류 발생: {}", user.getId(), e.getMessage());
            }
        }
    }

    private void processDailyAnalysisForUsers(List<User> users) {
        for (User user : users) {
            processAnalysisForUser(user);
        }
    }

    private void processAnalysisForUser(User user) {
        try {
            generateAndSaveMoodAnalysis(user, null, null);
            log.info("사용자 ID {}를 위한 감정 분석이 생성되었습니다.", user.getId());
        } catch (Exception e) {
            log.error("사용자 ID {}의 감정 분석 생성 중 오류 발생: {}", user.getId(), e.getMessage());
        }
    }
}
