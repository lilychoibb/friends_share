package com.friends.api.controller;

import java.time.Instant;
import java.util.List;
import com.friends.api.common.ApiResponse;
import com.friends.api.dto.weather.WeatherDataRequest;
import com.friends.api.dto.weather.WeatherDataResponse;
import com.friends.api.security.CurrentUser;
import com.friends.api.security.UserPrincipal;
import com.friends.api.service.WeatherService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/weather")
@RequiredArgsConstructor
public class WeatherController {

    private final WeatherService weatherService;

    @PostMapping
    public ResponseEntity<ApiResponse<WeatherDataResponse>> saveWeatherData(
            @CurrentUser UserPrincipal userPrincipal,
            @Valid @RequestBody WeatherDataRequest weatherDataRequest
    ) {
        WeatherDataResponse weatherDataResponse = weatherService.saveWeatherData(userPrincipal.getUser(), weatherDataRequest);

        return ResponseEntity.ok(ApiResponse.success(weatherDataResponse));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<WeatherDataResponse>> getWeatherData(
            @CurrentUser UserPrincipal userPrincipal,
            @PathVariable String id
    ) {
        WeatherDataResponse weatherDataResponse = weatherService.getWeatherDataById(userPrincipal.getUser(), id);

        return ResponseEntity.ok(ApiResponse.success(weatherDataResponse));
    }

    @GetMapping
    public ResponseEntity<ApiResponse<List<WeatherDataResponse>>> getWeatherDataByDateRange(
            @CurrentUser UserPrincipal userPrincipal,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant startDate,
            @RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) Instant endDate
    ) {
        List<WeatherDataResponse> weatherDataResponses = weatherService.getWeatherData(
                userPrincipal.getUser(), startDate, endDate);

        return ResponseEntity.ok(ApiResponse.success(weatherDataResponses));
    }
}
