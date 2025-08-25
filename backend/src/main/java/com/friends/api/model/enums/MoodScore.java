package com.friends.api.model.enums;

import lombok.Getter;

/**
 * 무드 타입별 점수 매핑 (1 ~ 10, 높을수록 긍정적)
 */
@Getter
public enum MoodScore {

    VERY_HAPPY(MoodType.VERY_HAPPY, 10.0),
    HAPPY(MoodType.HAPPY, 8.0),
    EXCITED(MoodType.EXCITED, 8.0),
    RELAXED(MoodType.RELAXED, 7.0),
    NEUTRAL(MoodType.NEUTRAL, 5.0),
    TIRED(MoodType.TIRED, 4.0),
    ANXIOUS(MoodType.ANXIOUS, 3.0),
    SAD(MoodType.SAD, 2.0),
    STRESSED(MoodType.STRESSED, 2.0),
    VERY_SAD(MoodType.VERY_SAD, 1.0);

    private static final double DEFAULT_SCORE = 5.0;

    private final MoodType moodType;
    private final double score;

    MoodScore(MoodType moodType, double score) {
        this.moodType = moodType;
        this.score = score;
    }

    /**
     * 무드 타입에 해당하는 점수를 반환합니다.
     *
     * @param moodType 점수를 조회할 무드 타입
     * @return 해당 무드 타입의 점수 (1 ~ 10), null이거나 매핑되지 않은 타입일 경우 기본값 반환
     */
    public static double getScoreForMoodType(MoodType moodType) {
        if (moodType == null) {
            return DEFAULT_SCORE;
        }

        for (MoodScore moodScore : values()) {
            if (moodScore.moodType == moodType) {
                return moodScore.score;
            }
        }

        return DEFAULT_SCORE;
    }

    /**
     * 문자열로부터 무드 타입의 점수를 안전하게 조회합니다.
     *
     * @param moodTypeStr 점수를 조회할 무드 타입 문자열
     * @return 해당 무드 타입의 점수 (1 ~ 10), 유효하지 않은 타입일 경우 기본값 반환
     */
    public static double getScoreForMoodTypeString(String moodTypeStr) {
        MoodType moodType = MoodType.fromStringOrNull(moodTypeStr);
        return getScoreForMoodType(moodType);
    }
}
