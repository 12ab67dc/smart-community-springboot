# Build the Spring Boot application with the Java version required by this project.
FROM maven:3.8.8-eclipse-temurin-8 AS build
WORKDIR /workspace

COPY pom.xml ./
COPY src ./src
RUN mvn -B -DskipTests package

FROM eclipse-temurin:8-jre-jammy
WORKDIR /app

COPY --from=build /workspace/target/*.jar /app/app.jar
# Keep the project's built-in sample images available when the upload volume is empty.
COPY --from=build /workspace/src/main/resources/static/upload/ /app/seed-upload/
COPY docker-entrypoint.sh /app/docker-entrypoint.sh

RUN chmod +x /app/docker-entrypoint.sh

ENV APP_UPLOAD_DIR=/app/uploads \
    TZ=Asia/Shanghai

EXPOSE 8080
ENTRYPOINT ["/app/docker-entrypoint.sh"]
