FROM eclipse-temurin:17-jdk
COPY . .
RUN ./mvnw clean package -DskipTests
CMD ["java", "-jar", "target/UPI_Without_Internet-0.0.1-SNAPSHOT.jar"]