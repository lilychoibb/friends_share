package com.friends.api.model;

import java.time.Instant;
import java.util.List;
import java.util.Objects;
import java.util.UUID;
import com.friends.api.dto.mood.MoodRequest;
import com.friends.api.model.enums.MoodType;
import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.EntityListeners;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.springframework.data.annotation.CreatedDate;
import org.springframework.data.annotation.LastModifiedDate;
import org.springframework.data.jpa.domain.support.AuditingEntityListener;
import jakarta.persistence.Enumerated;
import jakarta.persistence.EnumType;
import com.friends.api.util.UuidToBinaryConverter;
import jakarta.persistence.Convert;

@Setter
@Getter
@Entity
@Builder
@NoArgsConstructor
@Table(name = "moods")
@EntityListeners(AuditingEntityListener.class)
public class Mood {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(columnDefinition = "BINARY(16)")
    @Convert(converter = UuidToBinaryConverter.class)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private MoodType type;

    @Column(columnDefinition = "TEXT")
    private String note;

    @ElementCollection
    @CollectionTable(name = "mood_activities", joinColumns = @JoinColumn(name = "mood_id"))
    @Column(name = "activity")
    private List<String> activities;

    @Column(nullable = false)
    private Instant date;

    @CreatedDate
    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    @LastModifiedDate
    @Column(nullable = false)
    private Instant updatedAt;

    public Mood(UUID id, User user, MoodType type, String note, List<String> activities,
                Instant date, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.user = user;
        this.type = type;
        this.note = note;
        this.activities = activities;
        this.date = date;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Mood fromRequest(User user, MoodType moodType, MoodRequest moodRequest, Instant moodDate) {
        return Mood.builder()
                .user(user)
                .type(moodType)
                .note(moodRequest.getNote())
                .activities(moodRequest.getActivities())
                .date(moodDate)
                .build();
    }

    public boolean isOwnedBy(User user) {
        return this.user.getId().equals(user.getId());
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        Mood mood = (Mood) o;

        return Objects.equals(id, mood.id) &&
               Objects.equals(user, mood.user) &&
               type == mood.type &&
               Objects.equals(note, mood.note) &&
               Objects.equals(activities, mood.activities) &&
               Objects.equals(date, mood.date) &&
               Objects.equals(createdAt, mood.createdAt) &&
               Objects.equals(updatedAt, mood.updatedAt);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id, user, type, note, activities, date, createdAt, updatedAt);
    }

    @Override
    public String toString() {
        return "Mood{" +
               "id=" + id +
               ", user=" + user +
               ", type=" + type +
               ", note='" + note + '\'' +
               ", activities=" + activities +
               ", date=" + date +
               ", createdAt=" + createdAt +
               ", updatedAt=" + updatedAt +
               '}';
    }
}
