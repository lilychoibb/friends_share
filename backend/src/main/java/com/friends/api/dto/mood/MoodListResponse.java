package com.friends.api.dto.mood;

import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.springframework.data.domain.Page;
import com.friends.api.model.Mood;

import java.util.List;
import java.util.Objects;

@Setter
@Getter
@Builder
@NoArgsConstructor
public class MoodListResponse {

    private List<MoodResponse> moods;
    private long total;
    private int page;
    private int limit;
    
    public MoodListResponse(List<MoodResponse> moods, long total, int page, int limit) {
        this.moods = moods;
        this.total = total;
        this.page = page;
        this.limit = limit;
    }
    
    public static MoodListResponse fromPageAndParams(List<MoodResponse> moodResponses, Page<Mood> moodPage, int page, int limit) {
        return MoodListResponse.builder()
                .moods(moodResponses)
                .total(moodPage.getTotalElements())
                .page(page)
                .limit(limit)
                .build();
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        MoodListResponse that = (MoodListResponse) o;

        return total == that.total &&
               page == that.page &&
               limit == that.limit &&
               Objects.equals(moods, that.moods);
    }
    
    @Override
    public int hashCode() {
        return Objects.hash(moods, total, page, limit);
    }
    
    @Override
    public String toString() {
        return "MoodListResponse{" +
                "moods=" + moods +
                ", total=" + total +
                ", page=" + page +
                ", limit=" + limit +
                '}';
    }
}
