# El contexto de build es una carpeta que solo contiene app.jar (ver job image en ci.yml).
FROM eclipse-temurin:17-jre

RUN groupadd --system --gid 10001 agrotours \
 && useradd --system --uid 10001 --gid agrotours --no-create-home agrotours

WORKDIR /app
COPY app.jar /app/app.jar

USER agrotours
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
