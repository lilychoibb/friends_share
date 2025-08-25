package com.friends.api.repository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import com.friends.api.dto.mood.MoodTypeCount;
import com.friends.api.model.Mood;
import com.friends.api.model.User;
import com.friends.api.model.enums.MoodType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

@Repository
public interface MoodRepository extends JpaRepository<Mood, UUID> {
    Page<Mood> findByUserAndDateBetweenOrderByDateDesc(User user, Instant startDate, Instant endDate, Pageable pageable);

    List<Mood> findByUserAndDateBetweenOrderByDateDesc(User user, Instant startDate, Instant endDate);

    Optional<Mood> findByUserAndDateBetween(User user, Instant startDate, Instant endDate);

    boolean existsByUserAndDateBetween(User user, Instant startDate, Instant endDate);

    /**
     * 사용자의 감정 유형별 개수를 조회합니다.
     *
     * @param user      사용자
     * @param startDate 시작 날짜
     * @param endDate   종료 날짜
     * @return 감정 유형별 개수 목록 (개수 기준 내림차순)
     */
    @Query("""
            SELECT new com.friends.api.dto.mood.MoodTypeCount(m.type, COUNT(m))
            FROM Mood m
            WHERE m.user = :user AND m.date BETWEEN :startDate AND :endDate
            GROUP BY m.type
            ORDER BY COUNT(m) DESC
            """)
    List<MoodTypeCount> findMoodTypeCountsByUserAndDateBetween(
            @Param("user") User user,
            @Param("startDate") Instant startDate,
            @Param("endDate") Instant endDate);

    /**
     * 특정 사용자와 무드 타입에 대해 가장 자주 기록된 활동을 찾습니다.
     *
     * @param user      사용자
     * @param moodType  무드 타입
     * @param startDate 시작 날짜
     * @param endDate   종료 날짜
     * @param limit     반환할 활동 수
     * @return 가장 자주 기록된 활동 목록
     */
    @Query(value = """
            SELECT a.activity
            FROM mood_activities a
            JOIN moods m ON a.mood_id = m.id
            WHERE m.user_id = :userId AND m.type = :moodTypeName
            AND m.date BETWEEN :startDate AND :endDate
            GROUP BY a.activity
            ORDER BY COUNT(a.activity) DESC
            LIMIT :limit
            """, nativeQuery = true)
    List<String> findCommonActivitiesByUserAndMoodType(
            @Param("userId") UUID userId,
            @Param("moodTypeName") String moodTypeName,
            @Param("startDate") Instant startDate,
            @Param("endDate") Instant endDate,
            @Param("limit") int limit);

    /**
     * 사용자의 특정 기간 동안의 모든 무드를 반환합니다.
     * 
     * @param user      사용자
     * @param startDate 시작 날짜
     * @param endDate   종료 날짜
     * @return 무드 목록 
     */
    @Query("""
            SELECT m FROM Mood m
            JOIN FETCH m.activities
            WHERE m.user = :user AND m.date BETWEEN :startDate AND :endDate
            ORDER BY m.date DESC
            """)
    List<Mood> findAllByUserWithActivities(
            @Param("user") User user,
            @Param("startDate") Instant startDate,
            @Param("endDate") Instant endDate);
}
