package com.friends.api.service;

import com.friends.api.dto.weather.WeatherDataRequest;
import com.friends.api.dto.weather.WeatherDataResponse;
import com.friends.api.model.User;

import java.time.Instant;
import java.util.List;

public interface WeatherService {
    WeatherDataResponse saveWeatherData(User user, WeatherDataRequest weatherDataRequest);
    WeatherDataResponse getWeatherDataById(User user, String weatherDataId);
    List<WeatherDataResponse> getWeatherData(User user, Instant startDate, Instant endDate);
    String getMostCommonWeatherCondition(User user, Instant startDate, Instant endDate);
    Double getAverageTemperature(User user, Instant startDate, Instant endDate);
}
