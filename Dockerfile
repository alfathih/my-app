# ---- Build stage ----
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /build

# Resolve dependencies first (better layer caching)
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Build and package the jar (runs tests via `mvn package`)
COPY src ./src
RUN mvn -B clean package

# ---- Runtime stage ----
FROM eclipse-temurin:17-jre-alpine
WORKDIR /app

COPY --from=build /build/target/my-app-1.0-SNAPSHOT.jar app.jar

# Run as non-root user
USER nobody

ENTRYPOINT ["java", "-jar", "app.jar"]
