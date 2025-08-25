CREATE TABLE if not exists mood_analysis (
    id BINARY(16) PRIMARY KEY,
    user_id BINARY(16) NOT NULL,
    most_frequent_mood VARCHAR(20),
    happiness_percentage DOUBLE,
    streak_days INT,
    total_count BIGINT,
    most_common_weather VARCHAR(100),
    average_temperature DOUBLE,
    analysis_text TEXT,
    analysis_date TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE weather_data (
    id BINARY(16) PRIMARY KEY,
    user_id BINARY(16) NOT NULL,
    `condition` VARCHAR(100) NOT NULL,
    temperature DOUBLE,
    humidity INT,
    location VARCHAR(255),
    date TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
