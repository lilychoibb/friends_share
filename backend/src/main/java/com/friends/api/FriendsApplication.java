package com.friends.api;

import com.friends.api.service.impl.MoodServiceImpl;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.jpa.repository.config.EnableJpaAuditing;

@EnableJpaAuditing
@SpringBootApplication
public class FriendsApplication {

    private static final Logger log = LoggerFactory.getLogger(MoodServiceImpl.class);

    public static void main(String[] args) {
        SpringApplication.run(FriendsApplication.class, args);
    }
}
