package com.friends.api.dto.weather;

import java.time.Instant;
import java.util.Objects;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.Setter;

@Setter
@Getter
public class WeatherDataRequest {

    @NotNull(message = "날씨 상태는 필수입니다")
    private String condition;

    private Double temperature;

    private Integer humidity;

    private String location;

    private Instant date;

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        WeatherDataRequest that = (WeatherDataRequest) o;

        return Objects.equals(condition, that.condition) &&
               Objects.equals(temperature, that.temperature) &&
               Objects.equals(humidity, that.humidity) &&
               Objects.equals(location, that.location) &&
               Objects.equals(date, that.date);
    }

    @Override
    public int hashCode() {
        return Objects.hash(condition, temperature, humidity, location, date);
    }

    @Override
    public String toString() {
        return "WeatherDataRequest{" +
               "condition='" + condition + '\'' +
               ", temperature=" + temperature +
               ", humidity=" + humidity +
               ", location='" + location + '\'' +
               ", date=" + date +
               '}';
    }
}
