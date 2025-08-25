package com.friends.api.model.enums;

public enum MoodType {
    VERY_HAPPY,
    HAPPY,
    NEUTRAL,
    SAD,
    VERY_SAD,
    ANXIOUS,
    STRESSED,
    TIRED,
    EXCITED,
    RELAXED;

    /**
     * 대소문자를 구분하지 않고 MoodType을 파싱합니다.
     * 
     * @param value 파싱할 문자열
     * @return 파싱된 MoodType
     * @throws IllegalArgumentException 유효하지 않은 값인 경우
     */
    public static MoodType fromString(String value) {
        if (value == null || value.trim().isEmpty()) {
            throw new IllegalArgumentException("MoodType 값이 null이거나 비어있습니다.");
        }
        
        try {
            return MoodType.valueOf(value.toUpperCase().trim());
        } catch (IllegalArgumentException e) {
            throw new IllegalArgumentException(
                String.format("유효하지 않은 MoodType 값입니다: '%s'. 유효한 값: %s", 
                    value, java.util.Arrays.toString(MoodType.values())), e);
        }
    }

    /**
     * 안전하게 MoodType을 파싱합니다. 실패시 null을 반환합니다.
     * 
     * @param value 파싱할 문자열
     * @return 파싱된 MoodType 또는 null
     */
    public static MoodType fromStringOrNull(String value) {
        try {
            return fromString(value);
        } catch (IllegalArgumentException e) {
            return null;
        }
    }

    /**
     * 안전하게 MoodType을 파싱합니다. 실패시 기본값을 반환합니다.
     * 
     * @param value 파싱할 문자열
     * @param defaultValue 기본값
     * @return 파싱된 MoodType 또는 기본값
     */
    public static MoodType fromStringOrDefault(String value, MoodType defaultValue) {
        try {
            return fromString(value);
        } catch (IllegalArgumentException e) {
            return defaultValue;
        }
    }

    /**
     * 클라이언트 호환성을 위해 소문자+underscore 형태로 변환합니다.
     * 
     * @return 소문자+underscore 형태의 문자열
     */
    public String toClientString() {
        return this.name().toLowerCase();
    }
}
