# Sample PR Analysis Guide

Use this guide to translate a proven sample PR into a local RRCP service upgrade.

## Group Changes by Concern

Build:
- Java version, Spring Boot version, dependency management, plugin changes.

Source:
- `javax` to `jakarta`, Spring Security, JPA/Hibernate, validation, servlet APIs, logging, serialization.

Tests:
- JUnit, Mockito, Cucumber, Spring test context, test properties, fixtures.

Configuration:
- Application properties, profile-specific settings, management/actuator keys, database settings.

Runtime:
- Dockerfile, Kubernetes manifests, Helm values, CI images, deployment descriptors.

## Map the Sample to the Local Service

Before editing cloned RRCP flows:

- Identify the sample jurisdiction and local jurisdiction.
- Identify equivalent modules and package roots.
- Match classes by responsibility, not only by name.
- Compare local tests and cucumber features against the sample changes.
- Preserve local regulator-specific constants, routing, topics, queues, schemas, and product names.

## Pattern Translation Rules

- If the sample PR changes only framework compatibility code, apply the same pattern to equivalent local code.
- If the sample PR changes business logic, inspect whether it is required for migration before applying it.
- If the sample PR removes deprecated configuration, remove the equivalent local configuration only after confirming the local property is not still used by local code or deployment scripts.
- If equivalent files differ significantly, make the smallest migration edit and let compile/tests reveal the next issue.
- If a sample PR has repeated changes across many files, consider a structured search before editing manually.

## Evidence to Capture

Record:

- Sample PR URL or `owner/repo#number`.
- Saved artifact directory.
- Patterns used.
- Patterns ignored and why.
- Commands run.
- Remaining compile/test/startup risks.
