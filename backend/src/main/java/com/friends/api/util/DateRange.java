package com.friends.api.util;

import java.time.DayOfWeek;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDateTime;
import java.time.ZoneId;

/**
 * 날짜 범위를 나타내는 유틸리티 클래스입니다.
 * 특정 기간(일별, 주별, 월별, 연별)의 시작과 끝 날짜를 계산합니다.
 */
public class DateRange {

    private final Instant startDate;
    private final Instant endDate;

    private DateRange(Instant startDate, Instant endDate) {
        this.startDate = startDate;
        this.endDate = endDate;
    }

    /**
     * 지정된 기간과 날짜에 대한 DateRange를 생성합니다.
     *
     * @param period 기간 (daily, weekly, monthly, yearly)
     * @param date   기준 날짜
     * @return 계산된 DateRange
     */
    public static DateRange of(String period, Instant date) {
        if (date == null) {
            date = Instant.now();
        }

        Instant startDate;
        Instant endDate;

        switch (period.toLowerCase()) {
            case "daily":
                startDate = getStartOfDay(date);
                endDate = getEndOfDay(date);
                break;
            case "weekly":
                startDate = getStartOfWeek(date);
                endDate = getEndOfWeek(date);
                break;
            case "monthly":
                startDate = getStartOfMonth(date);
                endDate = getEndOfMonth(date);
                break;
            case "yearly":
                startDate = getStartOfYear(date);
                endDate = getEndOfYear(date);
                break;
            default:
                throw new IllegalArgumentException("유효하지 않은 기간입니다. daily, weekly, monthly, yearly 중 하나여야 합니다");
        }

        return new DateRange(startDate, endDate);
    }

    /**
     * 기본 날짜 범위를 생성합니다. 시작일이 null이면 30일 전, 종료일이 null이면 현재 시간으로 설정합니다.
     *
     * @param startDate 시작 날짜 (null 가능)
     * @param endDate   종료 날짜 (null 가능)
     * @return 계산된 DateRange
     */
    public static DateRange of(Instant startDate, Instant endDate) {
        if (startDate == null) {
            startDate = Instant.now().minus(Duration.ofDays(30));
        }
        if (endDate == null) {
            endDate = Instant.now();
        }

        return new DateRange(startDate, endDate);
    }

    public Instant getStartDate() {
        return startDate;
    }

    public Instant getEndDate() {
        return endDate;
    }

    private static Instant getStartOfDay(Instant instant) {
        LocalDateTime ldt = LocalDateTime.ofInstant(instant, ZoneId.systemDefault());
        return ldt.toLocalDate().atStartOfDay(ZoneId.systemDefault()).toInstant();
    }

    private static Instant getEndOfDay(Instant instant) {
        LocalDateTime ldt = LocalDateTime.ofInstant(instant, ZoneId.systemDefault());
        return ldt.toLocalDate().atTime(23, 59, 59).atZone(ZoneId.systemDefault()).toInstant();
    }

    private static Instant getStartOfWeek(Instant instant) {
        LocalDateTime ldt = LocalDateTime.ofInstant(instant, ZoneId.systemDefault());
        return ldt.toLocalDate().with(DayOfWeek.MONDAY).atStartOfDay(ZoneId.systemDefault()).toInstant();
    }

    private static Instant getEndOfWeek(Instant instant) {
        LocalDateTime ldt = LocalDateTime.ofInstant(instant, ZoneId.systemDefault());
        return ldt.toLocalDate().with(DayOfWeek.SUNDAY).atTime(23, 59, 59).atZone(ZoneId.systemDefault()).toInstant();
    }

    private static Instant getStartOfMonth(Instant instant) {
        LocalDateTime ldt = LocalDateTime.ofInstant(instant, ZoneId.systemDefault());
        return ldt.toLocalDate().withDayOfMonth(1).atStartOfDay(ZoneId.systemDefault()).toInstant();
    }

    private static Instant getEndOfMonth(Instant instant) {
        LocalDateTime ldt = LocalDateTime.ofInstant(instant, ZoneId.systemDefault());
        return ldt.toLocalDate().withDayOfMonth(ldt.toLocalDate().lengthOfMonth())
                .atTime(23, 59, 59).atZone(ZoneId.systemDefault()).toInstant();
    }

    private static Instant getStartOfYear(Instant instant) {
        LocalDateTime ldt = LocalDateTime.ofInstant(instant, ZoneId.systemDefault());
        return ldt.toLocalDate().withDayOfYear(1).atStartOfDay(ZoneId.systemDefault()).toInstant();
    }

    private static Instant getEndOfYear(Instant instant) {
        LocalDateTime ldt = LocalDateTime.ofInstant(instant, ZoneId.systemDefault());
        return ldt.toLocalDate().withDayOfYear(ldt.toLocalDate().lengthOfYear())
                .atTime(23, 59, 59).atZone(ZoneId.systemDefault()).toInstant();
    }
}
