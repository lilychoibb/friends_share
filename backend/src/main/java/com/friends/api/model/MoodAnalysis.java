package com.friends.api.model;

import java.time.Instant;
import java.util.Objects;
import java.util.UUID;
import com.friends.api.model.enums.MoodType;
import com.friends.api.util.UuidToBinaryConverter;
import jakarta.persistence.Column;
import jakarta.persistence.Convert;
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

@Setter
@Getter
@Entity
@Builder
@NoArgsConstructor
@Table(name = "mood_analysis")
@EntityListeners(AuditingEntityListener.class)
public class MoodAnalysis {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(columnDefinition = "BINARY(16)")
    @Convert(converter = UuidToBinaryConverter.class)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(nullable = true)
    private MoodType mostFrequentMood;

    @Column(nullable = true)
    private Double happinessPercentage;

    @Column(nullable = true)
    private Integer streakDays;

    @Column(nullable = true)
    private Long totalCount;

    @Column(nullable = true)
    private String mostCommonWeather;

    @Column(nullable = true)
    private Double averageTemperature;

    @Column(columnDefinition = "TEXT")
    private String analysisText;

    @Column(nullable = false)
    private Instant analysisDate;

    @CreatedDate
    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    @LastModifiedDate
    @Column(nullable = false)
    private Instant updatedAt;

    public MoodAnalysis(UUID id, User user, MoodType mostFrequentMood, Double happinessPercentage,
                        Integer streakDays, Long totalCount, String mostCommonWeather,
                        Double averageTemperature, String analysisText, Instant analysisDate,
                        Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.user = user;
        this.mostFrequentMood = mostFrequentMood;
        this.happinessPercentage = happinessPercentage;
        this.streakDays = streakDays;
        this.totalCount = totalCount;
        this.mostCommonWeather = mostCommonWeather;
        this.averageTemperature = averageTemperature;
        this.analysisText = analysisText;
        this.analysisDate = analysisDate;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        MoodAnalysis that = (MoodAnalysis) o;

        return Objects.equals(id, that.id) &&
               Objects.equals(user, that.user) &&
               mostFrequentMood == that.mostFrequentMood &&
               Objects.equals(happinessPercentage, that.happinessPercentage) &&
               Objects.equals(streakDays, that.streakDays) &&
               Objects.equals(totalCount, that.totalCount) &&
               Objects.equals(mostCommonWeather, that.mostCommonWeather) &&
               Objects.equals(averageTemperature, that.averageTemperature) &&
               Objects.equals(analysisText, that.analysisText) &&
               Objects.equals(analysisDate, that.analysisDate) &&
               Objects.equals(createdAt, that.createdAt) &&
               Objects.equals(updatedAt, that.updatedAt);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id, user, mostFrequentMood, happinessPercentage, streakDays, totalCount,
                mostCommonWeather, averageTemperature, analysisText, analysisDate, createdAt, updatedAt);
    }

    @Override
    public String toString() {
        return "MoodAnalysis{" +
               "id=" + id +
               ", user=" + user +
               ", mostFrequentMood=" + mostFrequentMood +
               ", happinessPercentage=" + happinessPercentage +
               ", streakDays=" + streakDays +
               ", totalCount=" + totalCount +
               ", mostCommonWeather='" + mostCommonWeather + '\'' +
               ", averageTemperature=" + averageTemperature +
               ", analysisText='" + analysisText + '\'' +
               ", analysisDate=" + analysisDate +
               ", createdAt=" + createdAt +
               ", updatedAt=" + updatedAt +
               '}';
    }
}
