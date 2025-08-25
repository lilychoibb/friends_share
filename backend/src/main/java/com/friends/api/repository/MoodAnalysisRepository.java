package com.friends.api.repository;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import com.friends.api.model.MoodAnalysis;
import com.friends.api.model.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface MoodAnalysisRepository extends JpaRepository<MoodAnalysis, UUID> {
    
    /**
     * 사용자의 가장 최근 감정 분석을 가져옵니다.
     *
     * @param user 사용자
     * @return 가장 최근 감정 분석
     */
    Optional<MoodAnalysis> findFirstByUserOrderByAnalysisDateDesc(User user);
    
    /**
     * 특정 날짜의 감정 분석이 존재하는지 확인합니다.
     *
     * @param user 사용자
     * @param startDate 시작 날짜
     * @param endDate 종료 날짜
     * @return 해당 날짜 범위 내 감정 분석이 존재하는지 여부
     */
    boolean existsByUserAndAnalysisDateBetween(User user, Instant startDate, Instant endDate);
    
    /**
     * 특정 날짜의 사용자 감정 분석을 가져옵니다.
     *
     * @param user 사용자
     * @param startDate 시작 날짜
     * @param endDate 종료 날짜
     * @return 해당 날짜 범위 내 감정 분석
     */
    Optional<MoodAnalysis> findByUserAndAnalysisDateBetween(User user, Instant startDate, Instant endDate);
    
    /**
     * 특정 날짜 범위 내에서 사용자의 가장 최근 감정 분석을 가져옵니다.
     *
     * @param user 사용자
     * @param startDate 시작 날짜
     * @param endDate 종료 날짜
     * @return 해당 날짜 범위 내 가장 최근 감정 분석
     */
    Optional<MoodAnalysis> findFirstByUserAndAnalysisDateBetweenOrderByAnalysisDateDesc(User user, Instant startDate, Instant endDate);
} 