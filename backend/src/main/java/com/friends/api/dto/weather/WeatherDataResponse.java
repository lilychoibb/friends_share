package com.friends.api.dto.weather;

import java.time.Instant;
import java.util.Objects;
import com.friends.api.model.WeatherData;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Setter
@Getter
@Builder
@NoArgsConstructor
public class WeatherDataResponse {

    private String id;
    private String userId;
    private String condition;
    private Double temperature;
    private Integer humidity;
    private String location;
    private Instant date;

    public WeatherDataResponse(String id, String userId, String condition, Double temperature,
                               Integer humidity, String location, Instant date) {
        this.id = id;
        this.userId = userId;
        this.condition = condition;
        this.temperature = temperature;
        this.humidity = humidity;
        this.location = location;
        this.date = date;
    }

    public static WeatherDataResponse fromWeatherData(WeatherData weatherData) {
        return WeatherDataResponse.builder()
                .id(weatherData.getId().toString())
                .userId(weatherData.getUser().getId().toString())
                .condition(weatherData.getCondition())
                .temperature(weatherData.getTemperature())
                .humidity(weatherData.getHumidity())
                .location(weatherData.getLocation())
                .date(weatherData.getDate())
                .build();
    }

    @Override
    public boolean equals(Object o) {
        if (this == o) return true;
        if (o == null || getClass() != o.getClass()) return false;
        WeatherDataResponse that = (WeatherDataResponse) o;

        return Objects.equals(id, that.id) &&
               Objects.equals(userId, that.userId) &&
               Objects.equals(condition, that.condition) &&
               Objects.equals(temperature, that.temperature) &&
               Objects.equals(humidity, that.humidity) &&
               Objects.equals(location, that.location) &&
               Objects.equals(date, that.date);
    }

    @Override
    public int hashCode() {
        return Objects.hash(id, userId, condition, temperature, humidity, location, date);
    }

    @Override
    public String toString() {
        return "WeatherDataResponse{" +
               "id='" + id + '\'' +
               ", userId='" + userId + '\'' +
               ", condition='" + condition + '\'' +
               ", temperature=" + temperature +
               ", humidity=" + humidity +
               ", location='" + location + '\'' +
               ", date=" + date +
               '}';
    }
}
