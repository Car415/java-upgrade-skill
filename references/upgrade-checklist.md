# Java 21 and Spring Boot 3.5.18 Upgrade Checklist

Use this checklist after confirming Java 21 and Maven 3.9.x, then reading the sample PR artifacts.

## Prerequisites

Run from the Maven repo root:

```powershell
java -version
mvn -version
where java
where mvn
```

Continue only when:

- Java reports major version 21.
- Maven reports Apache Maven 3.9.x.
- Maven is running on Java 21.

## Build Files

- Set Java release/source/target/toolchain to 21.
- Set Spring Boot version to 3.5.18.
- Align Spring dependency management and imported BOMs with Spring Boot 3.
- Update compiler, surefire, failsafe, jacoco, checkstyle, spotbugs, protobuf, OpenAPI, docker, and release plugins only where required.
- Remove explicit dependency versions that Spring Boot 3 now manages, unless the sample PR deliberately keeps them.
- Replace dependencies that are not Jakarta-compatible.

## Source Code

- Replace Java EE imports with Jakarta imports: servlet, validation, persistence, annotation, transaction, activation, mail, JAXB.
- Review Spring Security configuration. Boot 3/Spring Security 6 removed older adapter patterns and changed matcher APIs.
- Review JPA/Hibernate behavior. Hibernate 6 has query, dialect, type, naming, and annotation changes.
- Review `RestTemplate`, `WebClient`, interceptors, HTTP status APIs, and serialization customizations.
- Review actuator endpoint names, metrics, health probes, and management properties.
- Review config property binding, constructor binding, and validation.

## Tests

- Update JUnit, Mockito, Spring test, WireMock, Cucumber, Testcontainers, and AssertJ usage when needed.
- Replace old Spring Security test helpers or matcher APIs.
- Fix test slices that fail due to changed auto-configuration.
- Keep behavior assertions intact; only change assertions when framework behavior legitimately changed.

## Configuration

- Update `application*.yml` and `application*.properties` keys renamed or removed in Spring Boot 3.
- Check logging configuration compatibility.
- Check database driver, migration tool, and Hibernate dialect settings.
- Check local profile, test profile, Kubernetes profile, and secrets/configmap references.

## Runtime and Deployment

- Update Docker base images to Java 21-compatible images following the sample PR.
- Update JVM flags that are obsolete or harmful on Java 21.
- Update CI image/toolchain setup.
- Update Helm/Kubernetes readiness/liveness probes only if required by changed actuator paths or ports.
- Confirm the application starts locally or in the team's normal Kubernetes workflow.

## Verification Order

1. Prerequisites: `java -version`, `mvn -version`, `where java`, `where mvn`.
2. Compile: `mvn -U -DskipTests clean compile`, or `mvn -U -pl <module> -am -DskipTests clean compile`.
3. Unit tests: `mvn test`, or `mvn -pl <module> -am test`.
4. Cucumber/integration tests: `mvn verify`, `mvn -P<profile-name> verify`, or the matching multi-module command.
5. Package/build image: `mvn -DskipTests package`, or `mvn -pl <module> -am -DskipTests package`, then the repo's Docker/image command if present.
6. Local startup.
7. Kubernetes deployment/startup validation when available.
