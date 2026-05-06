# VS Code Copilot Agent Mode Guide

Use this guide when running the RRCP Java 21 / Spring Boot 3.5.18 upgrade through VS Code Copilot Agent Mode.

## Recommended Workspace Setup

Place these files inside the target service repository so Copilot can read and use them:

```text
.github/
  copilot-instructions.md
.upgrade-skill/
  SKILL.md
  scripts/
    Get-GitHubPullRequestChanges.ps1
  references/
    upgrade-checklist.md
    sample-pr-analysis.md
    copilot-agent-mode.md
```

If your company already has a standard Copilot instructions file, merge the content below into that file instead of replacing it.

## `.github/copilot-instructions.md` Content

Copy this into the target repository's `.github/copilot-instructions.md`:

```markdown
# RRCP Java 21 / Spring Boot 3.5.18 Upgrade Instructions

When asked to upgrade this service to Java 21 and Spring Boot 3.5.18, follow `.upgrade-skill/SKILL.md`.

This repository is a Maven-based RRCP Spring Boot micro-service. RRCP services for ASIC, HKMA, KRX, PBI, MAS, and JFSA often contain cloned or near-cloned flows such as acquisition, eligibility, and submission. Use the provided proven sample PRs as the migration source of truth, but preserve this service's local jurisdiction-specific behavior.

Before editing:
- Check prerequisites with `java -version`, `mvn -version`, `where java`, and `where mvn`.
- Continue only when Java is 21 and Maven is 3.9.x.
- Fetch sample PR artifacts with `.upgrade-skill/scripts/Get-GitHubPullRequestChanges.ps1`.
- Read `.upgrade-skill/references/sample-pr-analysis.md`.
- Read `.upgrade-skill/references/upgrade-checklist.md`.
- Produce a short migration plan listing files, expected change categories, and exact Maven verification commands.

While editing:
- Apply sample PR patterns to equivalent local files.
- Upgrade Java declarations to 21.
- Upgrade Spring Boot to 3.5.18.
- Apply Jakarta, Spring Security, JPA/Hibernate, test, Docker, Kubernetes, and CI changes only when supported by the sample PR, local code, or compile/test feedback.
- Do not rewrite business logic unless it is necessary for the framework migration.

Verification order:
1. Prerequisite check: `java -version`, `mvn -version`, `where java`, `where mvn`.
2. Compile: `mvn -U -DskipTests clean compile`, or `mvn -U -pl <module> -am -DskipTests clean compile` for multi-module repos.
3. Unit tests: `mvn test`, or `mvn -pl <module> -am test`.
4. Cucumber or integration tests when present: `mvn verify`, `mvn -P<profile-name> verify`, or the matching multi-module form.
5. Package: `mvn -DskipTests package`, or `mvn -pl <module> -am -DskipTests package`.
6. Local or Kubernetes startup validation when available.

Report sample PRs used, files changed, commands run, outcomes, and unresolved risks.
```

## First Copilot Agent Prompt

Use this as the first prompt in Copilot Agent Mode:

```text
You are running the RRCP Java 21 / Spring Boot 3.5.18 upgrade workflow.

Read these local instructions first:
- .upgrade-skill/SKILL.md
- .upgrade-skill/references/copilot-agent-mode.md
- .upgrade-skill/references/sample-pr-analysis.md
- .upgrade-skill/references/upgrade-checklist.md

Target:
- Upgrade this repository from Java 8 and Spring Boot 2.6.4 to Java 21 and Spring Boot 3.5.18.
- This is a Maven application. Require Java 21 and Maven 3.9.x before editing.
- Use the proven sample PR(s) below as the migration pattern source of truth.
- Preserve this service's local jurisdiction-specific behavior.

Sample PR(s):
- <owner>/<repo>#<pr-number>

GitHub API:
- Use PowerShell script .upgrade-skill/scripts/Get-GitHubPullRequestChanges.ps1.
- Use $env:GITHUB_TOKEN for authentication.
- Save PR artifacts to .upgrade-sample-prs/.

Before editing files:
1. Run `java -version`, `mvn -version`, `where java`, and `where mvn`.
2. Stop if Java is not 21 or Maven is not 3.9.x.
3. Inspect the repo and sample PR artifacts.
4. Produce a concise migration plan with likely files to change and exact Maven verification commands.

After I approve the plan, implement incrementally and run:
- `mvn -U -DskipTests clean compile` or `mvn -U -pl <module> -am -DskipTests clean compile`
- `mvn test` or `mvn -pl <module> -am test`
- `mvn verify`, `mvn -P<profile-name> verify`, or the matching multi-module command when cucumber/integration tests are present
- `mvn -DskipTests package` or `mvn -pl <module> -am -DskipTests package`
- startup validation if available
```

## Implementation Prompt After Plan Approval

Use this after reviewing the plan:

```text
Proceed with the migration plan.

Work incrementally:
- Make the smallest coherent set of changes.
- Run `mvn -U -DskipTests clean compile` after build/dependency changes, using `-pl <module> -am` if this is a multi-module repo.
- Use compiler and test failures as feedback.
- Preserve local business behavior and jurisdiction-specific configuration.
- Keep sample PR artifacts under .upgrade-sample-prs/.

After each major stage, summarize what changed and what command result drove the next step.
```

## PR Fetch Command Template

Run from the target repo root:

```powershell
$env:GITHUB_TOKEN = '<github-pat>'
.\.upgrade-skill\scripts\Get-GitHubPullRequestChanges.ps1 `
  -Owner '<owner>' `
  -Repo '<repo>' `
  -PullRequestNumber <number> `
  -OutputDirectory '.upgrade-sample-prs'
```

For GitHub Enterprise:

```powershell
.\.upgrade-skill\scripts\Get-GitHubPullRequestChanges.ps1 `
  -Owner '<owner>' `
  -Repo '<repo>' `
  -PullRequestNumber <number> `
  -ApiBaseUrl 'https://github.my-company.com/api/v3' `
  -OutputDirectory '.upgrade-sample-prs'
```

## Copilot Guardrails

- Keep the sample PR diff visible to Copilot by leaving `.upgrade-sample-prs/**/summary.md`, `files.json`, and `patch.diff` in the workspace.
- Do not let Copilot guess build commands. Ask it to use the Maven command playbook in `.upgrade-skill/SKILL.md`.
- If Copilot proposes broad refactors unrelated to Java 21 or Spring Boot 3.5.18, ask it to narrow the change to migration compatibility.
- If Copilot cannot access GitHub API because of network or token restrictions, run the PowerShell script manually in the VS Code terminal and ask Copilot to read the saved artifacts.
- If a command fails, ask Copilot to explain the failure evidence before editing again.
- Use source control diff review frequently. The desired output is a migration PR that looks like the proven sample PR translated to this local service.
