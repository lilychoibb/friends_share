package com.friends.api.service.mood;

import java.util.EnumSet;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import com.friends.api.dto.mood.MoodTypeCount;
import com.friends.api.model.enums.MoodType;

/**
 * 감정 유형별 통계 정보를 담는 클래스입니다.
 */
public class MoodTypeStats {

    private final Map<MoodType, Long> counts;

    private static final EnumSet<MoodType> HAPPY_MOOD_TYPES =
            EnumSet.of(MoodType.VERY_HAPPY, MoodType.HAPPY, MoodType.EXCITED);

    public MoodTypeStats(Map<MoodType, Long> counts) {
        this.counts = new HashMap<>(counts);

        for (MoodType type : MoodType.values()) {
            if (!this.counts.containsKey(type)) {
                this.counts.put(type, 0L);
            }
        }
    }

    /**
     * 특정 감정 유형의 개수를 반환합니다.
     */
    public long getCount(MoodType type) {
        return counts.getOrDefault(type, 0L);
    }

    /**
     * 가장 많이 발생한 감정 유형을 반환합니다.
     */
    public MoodType getPrimaryMood() {
        return counts.entrySet().stream()
                .max(Map.Entry.comparingByValue())
                .map(Map.Entry::getKey)
                .orElse(null);
    }

    /**
     * 감정 유형을 문자열 키로 변환한 맵을 반환합니다.
     */
    public Map<String, Long> toStringMap() {
        Map<String, Long> result = new HashMap<>();

        for (MoodType type : MoodType.values()) {
            result.put(type.toString().toLowerCase(), getCount(type));
        }

        return result;
    }

    /**
     * 전체 감정 개수를 반환합니다.
     */
    public long getTotalCount() {
        return counts.values().stream().mapToLong(Long::longValue).sum();
    }

    /**
     * 긍정적인 감정 개수를 반환합니다.
     */
    public long getHappyMoodsCount() {
        return HAPPY_MOOD_TYPES.stream()
                .mapToLong(this::getCount)
                .sum();
    }

    /**
     * 긍정적인 감정의 비율을 반환합니다 (%).
     */
    public double getHappinessPercentage() {
        long total = getTotalCount();
        if (total == 0) return 0.0;

        return Math.round((double) getHappyMoodsCount() / total * 1000) / 10.0;
    }

    /**
     * MoodTypeCount 목록으로부터 MoodTypeStats 객체를 생성합니다.
     */
    public static MoodTypeStats fromMoodTypeCounts(List<MoodTypeCount> moodCounts) {
        Map<MoodType, Long> countsMap = new HashMap<>();

        for (MoodTypeCount count : moodCounts) {
            countsMap.put(count.getType(), count.getCount());
        }

        return new MoodTypeStats(countsMap);
    }
}
