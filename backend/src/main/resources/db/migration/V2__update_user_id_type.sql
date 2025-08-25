-- Drop the tables in reverse order of dependency
DROP TABLE IF EXISTS mood_activities;
DROP TABLE IF EXISTS moods;
DROP TABLE IF EXISTS users;

-- Recreate the users table with BINARY(16) for UUID
CREATE TABLE users (
    id BINARY(16) PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(100) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Recreate the moods table with BINARY(16) for UUID
CREATE TABLE moods (
    id BINARY(16) PRIMARY KEY,
    user_id BINARY(16) NOT NULL,
    type VARCHAR(20) NOT NULL,
    note TEXT,
    date TIMESTAMP NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Recreate the mood_activities table
CREATE TABLE mood_activities (
    mood_id BINARY(16) NOT NULL,
    activity VARCHAR(100) NOT NULL,
    PRIMARY KEY (mood_id, activity),
    FOREIGN KEY (mood_id) REFERENCES moods(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci; 