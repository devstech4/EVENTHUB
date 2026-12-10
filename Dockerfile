# Multi-stage Docker build for EventHub (Java 21 + Spring Boot WAR)
FROM eclipse-temurin:21-jdk AS build
WORKDIR /workspace

COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN chmod +x mvnw

COPY src/ src/
RUN ./mvnw -B -DskipTests clean package

# Spring Boot repackages the WAR so it can run with java -jar.
FROM eclipse-temurin:21-jre
WORKDIR /app

RUN useradd --system --uid 10001 --create-home appuser

COPY --from=build /workspace/target/EventHub.war /app/EventHub.war
RUN chown appuser:appuser /app/EventHub.war

EXPOSE 10000
ENV UPLOAD_DIR=/var/data/uploads

# Render mounts the persistent disk at /var/data. Fix its ownership at
# container startup, then run the application as the unprivileged appuser.
ENTRYPOINT ["sh", "-c", "mkdir -p /var/data/uploads && chown appuser:appuser /var/data /var/data/uploads && exec runuser -u appuser -- java -Dserver.port=${PORT:-10000} -jar /app/EventHub.war"]
