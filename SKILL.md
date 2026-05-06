---
name: rrcp-java21-springboot-upgrade
description: Standardize Maven-based RRCP micro-service upgrades from Java 8 and Spring Boot 2.6.4 to Java 21 and Spring Boot 3.5.18 by applying patterns from one or more proven sample PRs. Use this skill whenever the user asks to upgrade an RRCP, regulator, jurisdiction, acquisition, eligibility, submission, or Maven Spring Boot micro-service using sample PRs, GitHub PR diffs, Java 21, Maven 3.9, Spring Boot 3.x, Jakarta migration, Kubernetes startup validation, unit tests, cucumber tests, VS Code Copilot Agent Mode, GitHub Copilot coding agent, or copied HKMA/ASIC/MAS/JFSA/KRX/PBI service patterns.
---

# RRCP Java 21 / Spring Boot Upgrade

Use this skill to upgrade a local Maven-based RRCP Spring Boot micro-service from Java 8 and Spring Boot 2.6.4 to Java 21 and Spring Boot 3.5.18 by learning from proven sample pull requests.

This skill is written to be usable in VS Code Copilot Agent Mode, because Copilot is the authorized coding assistant for this workflow. When using this outside Codex, paste the relevant sections of this skill into Copilot Chat or store them as workspace instructions. Read `references/copilot-agent-mode.md` for the Copilot setup and prompt templates.

The important idea is that RRCP services across jurisdictions are often cloned or near-cloned. Treat the sample PR as the source of truth for how this codebase family should move, then adapt it carefully to the local service instead of applying a generic Spring migration recipe.

## Expected Inputs

Ask for or infer these inputs:

- Local repository path for the service to upgrade.
- One or more sample PR URLs or PR coordinates: `owner/repo#number`.
- GitHub authentication method for API calls. Prefer a PAT in `$env:GITHUB_TOKEN`; accept an explicit script parameter only if the user asks.
- Maven module name or Maven profiles if the repo is multi-module or has non-standard test profiles.
- Jurisdiction or service mapping when obvious from the request, such as `ASIC acquisition cloned from HKMA acquisition`.

If any input is missing but discoverable from the current repository, inspect the repo first before asking.

## Workflow

1. Check prerequisites before editing.
   - Confirm the shell is using Java 21 and Maven 3.9.x.
   - Stop and ask the user to switch environment if Java is not 21 or Maven is not 3.9.x.
   - Run these commands from the repository root:

```powershell
java -version
mvn -version
where java
where mvn
```

   - Expected signals:
     - `java -version` reports major version `21`.
     - `mvn -version` reports `Apache Maven 3.9.x`.
     - `mvn -version` shows Java home/version pointing to Java 21.

2. Inspect the local Maven repository.
   - Confirm `pom.xml` exists at the root or identify the parent/root POM.
   - If the repo has multiple modules, identify the target module and dependent modules.
   - Find Java version declarations, Spring Boot version declarations, parent POMs, BOMs, Maven plugin versions, Dockerfiles, Helm charts, Kubernetes manifests, CI files, and test profiles.
   - Check for generated code, OpenAPI clients, JAXB, javax imports, validation annotations, security configuration, actuator usage, and custom starters.

3. Fetch the sample PR changes through the GitHub API.
   - Use `scripts/Get-GitHubPullRequestChanges.ps1`.
   - Save API output under a local upgrade working folder, for example `.upgrade-sample-prs/`.
   - Prefer structured JSON from the GitHub API over scraping HTML or relying on `git diff` only.

4. Understand the sample PR before editing.
   - Group changes by concern: build, source code, tests, configuration, Docker/Kubernetes, CI, documentation.
   - Identify mechanical patterns, for example `javax.*` to `jakarta.*`, Spring Security configuration changes, JPA/Hibernate changes, test annotation changes, Mockito/JUnit updates, Maven plugin updates, and container base image changes.
   - Identify jurisdiction-specific names in the sample PR and map them to the local service names.
   - Do not blindly copy business logic. Apply the migration pattern to the matching local code.

5. Create a local upgrade plan.
   - List files likely to change.
   - Call out sample PR patterns that directly map to this service.
   - Call out uncertain changes that need compile or test feedback.
   - Include the exact Maven commands to run for this repo. If the repo is multi-module, use the `-pl <module> -am` form.
   - Keep edits tightly scoped to the Java 21 / Spring Boot 3.5.18 migration.

6. Implement changes incrementally.
   - Update Java version to 21 everywhere it is declared.
   - Update Spring Boot to 3.5.18 and align Spring dependency management.
   - Update Maven plugins to versions compatible with Java 21.
   - Replace `javax.*` APIs with `jakarta.*` APIs where required by Spring Boot 3.
   - Update Spring Security, validation, persistence, servlet, messaging, actuator, and test APIs based on compiler feedback and sample PR patterns.
   - Update Docker/Kubernetes/CI runtime images and environment settings only when the sample PR or local repo clearly indicates the expected pattern.
   - Preserve local service behavior and jurisdiction-specific names.

7. Verify with real Maven commands.
   - Run prerequisite checks first.
   - Run compile after build/dependency changes.
   - Run unit tests.
   - Run cucumber or integration tests if present.
   - Run package/build.
   - If the repo has local Kubernetes or container startup instructions and the user expects deployment readiness, build the image and validate startup using the local repo's established workflow.
   - Use test failures as evidence for the next small edit cycle.

8. Report the result.
   - Summarize sample PRs used.
   - Summarize changed areas.
   - List commands run and outcomes.
   - Call out unresolved failures or manual follow-ups.

## Maven Command Playbook

Run commands from the Maven root directory unless the repo's README or sample PR shows a different command.

Prerequisite check:

```powershell
java -version
mvn -version
where java
where mvn
```

Root single-module service:

```powershell
mvn -U -DskipTests clean compile
mvn test
mvn verify
mvn -DskipTests package
```

Multi-module service, replacing `<module>` with the application module:

```powershell
mvn -U -pl <module> -am -DskipTests clean compile
mvn -pl <module> -am test
mvn -pl <module> -am verify
mvn -pl <module> -am -DskipTests package
```

If cucumber tests are bound to a Maven profile, inspect `pom.xml` for profile names and use the matching profile:

```powershell
mvn -P<profile-name> verify
```

For multi-module profile runs:

```powershell
mvn -pl <module> -am -P<profile-name> verify
```

If `mvn verify` runs slow integration suites that require unavailable infrastructure, still run `mvn -DskipTests package` and report exactly which verification was skipped and why.

Useful Maven inspection commands:

```powershell
mvn help:effective-pom -Doutput=target\effective-pom.xml
mvn dependency:tree
mvn -DskipTests validate
```

## GitHub PR Fetching

Use the bundled PowerShell helper:

```powershell
$env:GITHUB_TOKEN = '<github-pat>'
.\scripts\Get-GitHubPullRequestChanges.ps1 `
  -Owner 'org-name' `
  -Repo 'repo-name' `
  -PullRequestNumber 1234 `
  -OutputDirectory '.upgrade-sample-prs'
```

For GitHub Enterprise:

```powershell
.\scripts\Get-GitHubPullRequestChanges.ps1 `
  -Owner 'org-name' `
  -Repo 'repo-name' `
  -PullRequestNumber 1234 `
  -ApiBaseUrl 'https://github.my-company.com/api/v3' `
  -Token $env:GITHUB_TOKEN `
  -OutputDirectory '.upgrade-sample-prs'
```

The script writes:

- `pr.json`: pull request metadata.
- `files.json`: changed files summary from the PR files API.
- `commits.json`: PR commits.
- `comments.json`: review comments when accessible.
- `patch.diff`: unified diff using the GitHub diff media type.
- `summary.md`: human-readable changed-file summary.

## Reference Files

The files under `references/` are supporting instructions. They keep the main `SKILL.md` short enough for Copilot to follow while still giving deeper guidance when needed.

- `references/copilot-agent-mode.md`: Read this first when running the workflow in VS Code Copilot Agent Mode. It contains the recommended repo layout, `.github/copilot-instructions.md` content, first Copilot prompt, implementation prompt, PR fetch commands, and Copilot guardrails.
- `references/upgrade-checklist.md`: Read this during planning and verification. It contains the Java 21 / Maven 3.9 prerequisite checks, Maven verification order, and migration checklist for build files, source code, tests, configuration, runtime, and deployment.
- `references/sample-pr-analysis.md`: Read this after fetching sample PR artifacts and before editing local files. It explains how to group PR changes, map HKMA/ASIC/MAS/JFSA/KRX/PBI cloned services, translate patterns, and avoid copying unrelated business logic.

Copilot should read only the reference files needed for the current step. For a normal VS Code Agent Mode upgrade, read all three once at the beginning.

## RRCP Mapping Guidance

RRCP jurisdictions share many cloned flows. When applying a sample PR:

- Map jurisdiction names and package paths explicitly before editing, for example `HKMA acquisition` to `ASIC acquisition`.
- Prefer matching by class responsibilities and test names, not only by filename.
- If a file is 80% identical, compare structure first, then apply the minimal equivalent migration edits.
- If the local jurisdiction has diverged, preserve the local divergence unless the sample PR clearly fixes a migration issue.
- Watch cloned test fixtures, cucumber features, application profiles, route names, queue/topic names, regulator identifiers, and Helm values.

## Output Style

When using this skill, keep the user updated with:

- Sample PRs fetched and where the artifacts were saved.
- Migration plan before broad edits.
- Verification command results.
- Remaining risks, especially failures in compile, unit tests, cucumber tests, container build, or Kubernetes startup.

Avoid claiming the upgrade is complete until the relevant build and test commands have actually passed.
