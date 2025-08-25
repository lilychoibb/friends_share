# 1. Build Stage
FROM openjdk:17-jdk-slim AS build

WORKDIR /app

# Copy Gradle setup
COPY gradle/ gradle/
COPY gradlew .
COPY build.gradle .
COPY settings.gradle .
RUN chmod +x ./gradlew

# Pre-download dependencies
RUN ./gradlew dependencies --no-daemon

# Copy source
COPY src/ src/

# Build the application
RUN ./gradlew build --no-daemon -x test

# 2. Patch Stage - Remove H2 migration scripts
FROM openjdk:17-jdk-slim AS patch

WORKDIR /patch

# Copy built jar
COPY --from=build /app/build/libs/*.jar app.jar

# Extract and remove H2 scripts
RUN mkdir extracted && \
    cd extracted && \
    jar -xf ../app.jar && \
    rm -rf BOOT-INF/classes/db/migration/h2 && \
    jar -cfM0 ../patched-app.jar . && \
    cd .. && \
    mv patched-app.jar app.jar && \
    rm -rf extracted

# 3. Final Runtime Image
FROM openjdk:17-jdk-slim

WORKDIR /app

COPY --from=patch /patch/app.jar app.jar

# Create user
#RUN useradd -m appuser
#USER appuser

# Run app
#ENTRYPOINT ["java", "-jar", "/app/app.jar"]
ENTRYPOINT ["java", "-Dspring.profiles.active=prod", "-Dlogging.level.root=INFO", "-jar", "/app/app.jar"]
