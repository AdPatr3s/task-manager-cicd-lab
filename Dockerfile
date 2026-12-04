FROM eclipse-temurin:21-jre
WORKDIR /app
COPY docker-input/task-manager-cicd-1.0.0.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar", "--server.port=8080"]
