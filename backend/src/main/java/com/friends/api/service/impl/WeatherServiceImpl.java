package com.friends.api.service.impl;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Collectors;
import com.friends.api.dto.weather.WeatherDataRequest;
import com.friends.api.dto.weather.WeatherDataResponse;
import com.friends.api.exception.BadRequestException;
import com.friends.api.exception.ResourceNotFoundException;
import com.friends.api.model.User;
import com.friends.api.model.WeatherData;
import com.friends.api.repository.WeatherDataRepository;
import com.friends.api.service.WeatherService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class WeatherServiceImpl implements WeatherService {

    private static final String RESOURCE_TYPE_WEATHER = "날씨";
    private static final String FIELD_ID = "id";
    private static final String ACCESS_DENIED_MESSAGE = "접근 권한이 없습니다";
    private static final String ACCESS_DENIED_CODE = "weather.access_denied";
    private static final String INVALID_ID_MESSAGE = "유효하지 않은 날씨 데이터 ID입니다";
    private static final String INVALID_ID_CODE = "weather.invalid_id";

    private final WeatherDataRepository weatherDataRepository;

    @Override
    @Transactional
    public WeatherDataResponse saveWeatherData(User user, WeatherDataRequest weatherDataRequest) {
        // 날짜 정보 가져오기
        Instant requestDate = weatherDataRequest.getDate() != null ? 
                weatherDataRequest.getDate() : Instant.now();
        
        // 해당 날짜의 시작과 끝을 계산 (날짜 기준으로)
        Instant startOfDay = getStartOfDay(requestDate);
        Instant endOfDay = getEndOfDay(requestDate);
        
        // 같은 날짜의 기존 날씨 데이터 확인
        Optional<WeatherData> existingWeatherData = weatherDataRepository
                .findByUserAndDateBetween(user, startOfDay, endOfDay);
        
        WeatherData weatherData;
        
        if (existingWeatherData.isPresent()) {
            // 기존 데이터가 있으면 업데이트
            weatherData = existingWeatherData.get();
            weatherData.setCondition(weatherDataRequest.getCondition());
            weatherData.setTemperature(weatherDataRequest.getTemperature());
            weatherData.setHumidity(weatherDataRequest.getHumidity());
            weatherData.setLocation(weatherDataRequest.getLocation());
        } else {
            // 기존 데이터가 없으면 새로 생성
            weatherData = WeatherData.fromWeatherDataRequest(user, weatherDataRequest);
        }
        
        weatherData = weatherDataRepository.save(weatherData);
        return WeatherDataResponse.fromWeatherData(weatherData);
    }

    // 날짜의 시작 시간 계산 (00:00:00)
    private Instant getStartOfDay(Instant instant) {
        LocalDate localDate = instant.atZone(ZoneId.systemDefault()).toLocalDate();
        return localDate.atStartOfDay(ZoneId.systemDefault()).toInstant();
    }
    
    // 날짜의 종료 시간 계산 (23:59:59.999999999)
    private Instant getEndOfDay(Instant instant) {
        LocalDate localDate = instant.atZone(ZoneId.systemDefault()).toLocalDate();
        return localDate.plusDays(1).atStartOfDay(ZoneId.systemDefault()).toInstant().minus(1, ChronoUnit.NANOS);
    }

    @Override
    public WeatherDataResponse getWeatherDataById(User user, String weatherDataId) {
        try {
            UUID id = parseWeatherDataId(weatherDataId);
            WeatherData weatherData = findWeatherDataById(id, weatherDataId);
            validateWeatherDataAccess(user, weatherData);

            return WeatherDataResponse.fromWeatherData(weatherData);
        } catch (IllegalArgumentException e) {
            throw new BadRequestException(INVALID_ID_MESSAGE, INVALID_ID_CODE);
        }
    }

    private UUID parseWeatherDataId(String weatherDataId) {
        return UUID.fromString(weatherDataId);
    }

    private WeatherData findWeatherDataById(UUID id, String weatherDataId) {
        return weatherDataRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException(RESOURCE_TYPE_WEATHER, FIELD_ID, weatherDataId));
    }

    private void validateWeatherDataAccess(User user, WeatherData weatherData) {
        if (!weatherData.isAccessibleBy(user)) {
            throw new BadRequestException(ACCESS_DENIED_MESSAGE, ACCESS_DENIED_CODE);
        }
    }

    @Override
    public List<WeatherDataResponse> getWeatherData(User user, Instant startDate, Instant endDate) {
        List<WeatherData> weatherDataList = weatherDataRepository.findByUserAndDateBetweenOrderByDateDesc(
                user, startDate, endDate);

        return weatherDataList.stream()
                .map(WeatherDataResponse::fromWeatherData)
                .collect(Collectors.toList());
    }

    @Override
    public String getMostCommonWeatherCondition(User user, Instant startDate, Instant endDate) {
        Object[] result = weatherDataRepository.findMostCommonWeatherCondition(user, startDate, endDate);
        if (result == null || result.length == 0) {
            return null;
        }

        return (String) result[0];
    }

    @Override
    public Double getAverageTemperature(User user, Instant startDate, Instant endDate) {
        return weatherDataRepository.findAverageTemperature(user, startDate, endDate);
    }
}

