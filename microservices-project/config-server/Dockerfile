# Multi-stage build
FROM maven:3.9-eclipse-temurin-17 AS builder

WORKDIR /app

# Copy parent pom
COPY pom.xml ../pom.xml

# Copy config-server pom and source
COPY config-server/pom.xml ./config-server/pom.xml
COPY config-server/src ./config-server/src

# Build the application
RUN cd .. && mvn clean package -DskipTests -pl config-server

# Runtime stage
FROM eclipse-temurin:17-jre-alpine

WORKDIR /app

# Copy the built jar from builder stage
COPY --from=builder /app/config-server/target/*.jar config-server.jar

# Expose port
EXPOSE 8888

# Health check
HEALTHCHECK --interval=30s --timeout=5s --start-period=15s --retries=3 \
    CMD wget -q -O- http://localhost:8888/actuator/health || exit 1

# Run the application
ENTRYPOINT ["java", "-jar", "config-server.jar"]
