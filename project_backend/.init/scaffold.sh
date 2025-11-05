#!/usr/bin/env bash
set -euo pipefail
WORKSPACE="/home/kavia/workspace/code-generation/uttar-pradesh-tourism-infrastructure-management-system-217333-217342/project_backend"
mkdir -p "$WORKSPACE" && cd "$WORKSPACE"
if [ -f pom.xml ] || [ -f build.gradle ] || [ -f settings.gradle ] || [ -d src ]; then printf "SCAFFOLD_SKIPPED\n" && exit 0; fi
cat > pom.xml <<'POM'
<project xmlns="http://maven.apache.org/POM/4.0.0">
  <modelVersion>4.0.0</modelVersion>
  <groupId>org.example</groupId>
  <artifactId>project-backend</artifactId>
  <version>0.0.1-SNAPSHOT</version>
  <parent>
    <groupId>org.springframework.boot</groupId>
    <artifactId>spring-boot-starter-parent</artifactId>
    <version>3.2.0</version>
    <relativePath/>
  </parent>
  <properties><java.version>17</java.version></properties>
  <dependencies>
    <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-web</artifactId></dependency>
    <dependency><groupId>com.h2database</groupId><artifactId>h2</artifactId><scope>runtime</scope></dependency>
    <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-actuator</artifactId></dependency>
    <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-test</artifactId><scope>test</scope></dependency>
  </dependencies>
  <build>
    <plugins>
      <plugin><groupId>org.springframework.boot</groupId><artifactId>spring-boot-maven-plugin</artifactId></plugin>
    </plugins>
  </build>
</project>
POM
mkdir -p src/main/java/org/example src/main/resources src/test/java/org/example
cat > src/main/java/org/example/Application.java <<'JAVA'
package org.example;
import org.springframework.boot.SpringApplication;import org.springframework.boot.autoconfigure.SpringBootApplication;import org.springframework.web.bind.annotation.GetMapping;import org.springframework.web.bind.annotation.RestController;
@SpringBootApplication
public class Application { public static void main(String[] args){ SpringApplication.run(Application.class,args); }
  @RestController static class H { @GetMapping("/") public String ok(){ return "ok"; } }
}
JAVA
cat > src/main/resources/application.properties <<'PROPS'
server.port=${PORT:8080}
server.address=127.0.0.1
spring.h2.console.enabled=true
spring.datasource.url=${DATABASE_URL:jdbc:h2:mem:devdb;DB_CLOSE_DELAY=-1}
management.endpoints.web.exposure.include=health,info
management.endpoint.health.show-details=never
PROPS
cat > src/test/java/org/example/ApplicationTests.java <<'TEST'
package org.example;import org.junit.jupiter.api.Test;import static org.junit.jupiter.api.Assertions.assertTrue;class ApplicationTests{ @Test void dummy(){ assertTrue(true); } }
TEST
printf "SCAFFOLD_OK\n"
