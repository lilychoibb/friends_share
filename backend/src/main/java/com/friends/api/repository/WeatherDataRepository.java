package com.friends.api.repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import com.friends.api.model.User;
import com.friends.api.model.WeatherData;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface WeatherDataRepository extends JpaRepository<WeatherData, UUID> {

    List<WeatherData> findByUserAndDateBetweenOrderByDateDesc(User user, Instant startDate, Instant endDate);

    Optional<WeatherData> findByUserAndDateBetween(User user, Instant startDate, Instant endDate);

    /**
     * 특정 기간 내 가장 많이 발생한 날씨 상태를 조회합니다.
     *
     * @param user      사용자
     * @param startDate 시작 날짜
     * @param endDate   종료 날짜
     * @return 가장 많이 발생한 날씨 상태와 그 횟수
     */
    @Query("""
            SELECT w.condition as condition, COUNT(w) as count
            FROM WeatherData w
            WHERE w.user = :user AND w.date BETWEEN :startDate AND :endDate
            GROUP BY w.condition
            ORDER BY COUNT(w) DESC
            LIMIT 1
            """)
    Object[] findMostCommonWeatherCondition(
            @Param("user") User user,
            @Param("startDate") Instant startDate,
            @Param("endDate") Instant endDate);

    /**
     * 특정 기간 내 평균 기온을 조회합니다.
     *
     * @param user      사용자
     * @param startDate 시작 날짜
     * @param endDate   종료 날짜
     * @return 평균 기온
     */
    @Query("""
            SELECT AVG(w.temperature)
            FROM WeatherData w
            WHERE w.user = :user AND w.date BETWEEN :startDate AND :endDate
            """)
    Double findAverageTemperature(
            @Param("user") User user,
            @Param("startDate") Instant startDate,
            @Param("endDate") Instant endDate);
}
