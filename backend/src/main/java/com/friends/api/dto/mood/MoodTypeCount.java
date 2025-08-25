package com.friends.api.dto.mood;

import com.friends.api.model.enums.MoodType;
import lombok.Getter;

/**
 * 감정 유형별 개수를 나타냅니다.
 */
@Getter
public class MoodTypeCount {

    private final MoodType type;
    private final Long count;

    public MoodTypeCount(MoodType type, Long count) {
        this.type = type;
        this.count = count;
    }

    @Override
    public String toString() {
        return "MoodTypeCount{" +
               "type=" + type +
               ", count=" + count +
               '}';
    }
}
