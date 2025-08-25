package com.friends.api.model;

import java.time.Instant;
import java.util.Objects;
import java.util.UUID;
import com.friends.api.dto.weather.WeatherDataRequest;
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

@Setter
@Getter
@Entity
@Builder
@NoArgsConstructor
@Table(name = "weather_data")
@EntityListeners(AuditingEntityListener.class)
public class WeatherData {

    @Id
    @GeneratedValue(strategy = GenerationType.UUID)
    @Column(columnDefinition = "BINARY(16)")
    @Convert(converter = UuidToBinaryConverter.class)
    private UUID id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(nullable = false)
    private String condition;

    @Column
    private Double temperature;

    @Column
    private Integer humidity;

    @Column
    private String location;

    @Column(nullable = false)
    private Instant date;

    @CreatedDate
    @Column(nullable = false, updatable = false)
    private Instant createdAt;

    @LastModifiedDate
    @Column(nullable = false)
    private Instant updatedAt;

    public WeatherData(UUID id, User user, String condition, Double temperature, Integer humidity,
                       String location, Instant date, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.user = user;
        this.condition = condition;
        this.temperature = temperature;
        this.humidity = humidity;
        this.location = location;
        this.date = date;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static WeatherData fromWeatherDataRequest(User user, WeatherDataRequest weatherDataRequest) {
        return WeatherData.builder()
                .user(user)
                .condition(weatherDataRequest.getCondition())
                .temperature(weatherDataRequest.getTemperature())
                .humidity(weatherDataRequest.getHumidity())
                .location(weatherDataRequest.getLocation())
                .date(weatherDataRequest.getDate() != null ? weatherDataRequest.getDate() : Instant.now())
                .build();
    }

    public boolean isAccessibleBy(User user) {
        return this.user.getId().equals(user.getId());
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        WeatherData that = (WeatherData) o;

        return Objects.equals(id, that.id) &&
               Objects.equals(user, that.user) &&
               Objects.equals(condition, that.condition) &&
               Objects.equals(temperature, that.temperature) &&
               Objects.equals(humidity, that.humidity) &&
               Objects.equals(location, that.location) &&
               Objects.equals(date, that.date) &&
               Objects.equals(createdAt, that.createdAt) &&
               Objects.equals(updatedAt, that.updatedAt);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id, user, condition, temperature, humidity, location, date, createdAt, updatedAt);
    }

    @Override
    public String toString() {
        return "WeatherData{" +
               "id=" + id +
               ", user=" + user +
               ", condition='" + condition + '\'' +
               ", temperature=" + temperature +
               ", humidity=" + humidity +
               ", location='" + location + '\'' +
               ", date=" + date +
               ", createdAt=" + createdAt +
               ", updatedAt=" + updatedAt +
               '}';
    }
}
