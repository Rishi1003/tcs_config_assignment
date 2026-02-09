# Multi-stage build
FROM maven:3.9-eclipse-temurin-17 AS builder

WORKDIR /app

# Copy parent pom
COPY pom.xml ../pom.xml

# Copy user-service pom and source
COPY user-service/pom.xml ./user-service/pom.xml
COPY user-service/src ./user-service/src

# Build the application
RUN cd .. && mvn clean package -DskipTests -pl user-service

# Runtime stage
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Copy the built jar from builder stage
COPY --from=builder /app/user-service/target/*.jar user-service.jar

# Expose port
EXPOSE 8081

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD wget -q -O- http://localhost:8081/api/users/health || exit 1

# Run the application
ENTRYPOINT ["java", "-jar", "user-service.jar"]
