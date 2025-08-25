package com.friends.api.dto.mood;

import java.time.Instant;
import java.util.List;
import java.util.Objects;
import com.friends.api.model.Mood;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Setter
@Getter
@Builder
@NoArgsConstructor
public class MoodResponse {

    private String id;
    private String userId;
    private String type;
    private String note;
    private List<String> activities;
    private Instant date;

    public MoodResponse(String id, String userId, String type, String note,
                        List<String> activities, Instant date) {
        this.id = id;
        this.userId = userId;
        this.type = type;
        this.note = note;
        this.activities = activities;
        this.date = date;
    }

    public static MoodResponse fromMood(Mood mood) {
        return MoodResponse.builder()
                .id(mood.getId().toString())
                .userId(mood.getUser().getId().toString())
                .type(mood.getType().toClientString())
                .note(mood.getNote())
                .activities(mood.getActivities())
                .date(mood.getDate())
                .build();
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        MoodResponse that = (MoodResponse) o;

        return Objects.equals(id, that.id) &&
               Objects.equals(userId, that.userId) &&
               Objects.equals(type, that.type) &&
               Objects.equals(note, that.note) &&
               Objects.equals(activities, that.activities) &&
               Objects.equals(date, that.date);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id, userId, type, note, activities, date);
    }

    @Override
    public String toString() {
        return "MoodResponse{" +
               "id='" + id + '\'' +
               ", userId='" + userId + '\'' +
               ", type='" + type + '\'' +
               ", note='" + note + '\'' +
               ", activities=" + activities +
               ", date=" + date +
               '}';
    }
}
