package com.friends.api.dto.mood;

import java.time.Instant;
import java.util.List;
import java.util.Objects;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Setter
@Getter
public class MoodRequest {

    @NotNull(message = "Mood type is required")
    private String type;

    private String note;

    private List<String> activities;

    private Instant date;

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        MoodRequest that = (MoodRequest) o;

        return Objects.equals(type, that.type) &&
               Objects.equals(note, that.note) &&
               Objects.equals(activities, that.activities) &&
               Objects.equals(date, that.date);
    }

    @Override
    public int hashCode() {
        return Objects.hash(type, note, activities, date);
    }

    @Override
    public String toString() {
        return "MoodRequest{" +
               "type='" + type + '\'' +
               ", note='" + note + '\'' +
               ", activities=" + activities +
               ", date=" + date +
               '}';
    }
}
