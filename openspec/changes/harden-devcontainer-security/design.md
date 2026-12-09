# Design

## Context

The devcontainer currently builds from `mcr.microsoft.com/devcontainers/base:ubuntu`
and applies package upgrades during the Docker build. Trivy is pinned to an old
0.54.1 image in GitHub Actions, while the build variants still contain
floating feature versions and runtime selections. The publish workflow already
creates a commit SHA tag, but the prebuilt configuration uses `latest`.

See `proposal.md` for motivation and the security delta specs for behavior.

## Goals / Non-Goals

**Goals:**
- Make image resolution reproducible where the repository controls the base
  reference and scanner release.
- Keep package upgrades and cleanup in the Docker build.
- Preserve complete HIGH/CRITICAL Trivy and Docker Scout evidence.
- Ensure publication succeeds independently of unresolved CVE findings.
- Keep the Dockerfile and each devcontainer build variant aligned.

**Non-Goals:**
- Add CVE allowlists or broad ignore rules.
- Make the repository require zero HIGH/CRITICAL findings.
- Replace the workshop image with a production distroless application image.
- Change workshop features or application behavior beyond security remediation.

## Decisions

- Pin `FROM mcr.microsoft.com/devcontainers/base:ubuntu@sha256:94b16432ea2c3aba5fa0bf349ed94a3486947a1c36f02392512ab1815eebc58e`
  in the Dockerfile. This digest resolved to the current public amd64 manifest
  on 2026-12-09. Docker and the security workflow must refresh it during future
  base-image updates rather than relying on `ubuntu`.
  - Alternative: continue using the floating `ubuntu` tag. Rejected because
    builds are non-reproducible and a security update may silently change input
    content.
- Pin Trivy to `aquasec/trivy:0.77.0@sha256:6c905f47039ccead7e05e9c452b9a880e02d5a410d7eb6b70fa17b54a3` (verify this value against the registry before implementation),
  or update the value to the reviewed manifest digest from the release review.
  - Alternative: use `latest`. Rejected because scanner behavior and database
    versions would drift.
  - Alternative: leave 0.54.1. Rejected because it is stale and may miss newer
    vulnerability data.
- Remove the Trivy HIGH/CRITICAL `--exit-code 1` enforcement from the
  post-publish security workflow. The workflow will continue to generate JSON
  and SARIF, summarize findings, and preserve artifacts.
  - Alternative: block the publish workflow. Rejected because the proposal
    expressly requires publication to remain available for images with no
    viable fix.
- Keep Docker Scout informational. Docker Scout remains secondary evidence and
  must not become a release gate.
- Keep commit-SHA and `latest` publication. The workflow already publishes both;
  planning should preserve it and add a pre-publish smoke check only when it
  can fail on build validity rather than CVE severity.
- Remove post-create Docker Scout installation. It is an unnecessary runtime
  network/install step and duplicates CI's image scanning. Keep the container
  feature-provided Trivy tool, since it is used by local scanning.
- After a local Trivy JSON report is produced, offer an explicit
  `--update-fixed` action that reads `FixedVersion` fields and upgrades only
  CRITICAL/HIGH apt packages with fix metadata. The script keeps unfixed findings
  visible and supports `--dry-run` for evidence without package mutation.
- Add CVE evidence to the workflow improvement loop. The loop reruns pinned
  Trivy against the latest published image, invokes `update-cves.sh --dry-run`,
  retains JSON and remediation evidence as a workflow artifact, and reports
  fixed/unfixed candidates in the existing improvement issue. Package mutation
  remains a human-reviewed Dockerfile or pinning change.
- Align Dockerfile package cleanup and feature installation:
  `apt-get update`, package upgrade, cache removal, and temporary archive
  removal in both Docker and feature build paths.

## Risks / Trade-offs

- A pinned base digest may lag a same-day security release until it is reviewed
  and refreshed. Mitigation: schedule digest review and rebuilds and surface
  stale base findings in the Trivy report.
- Pinning the Trivy manifest digest may block scanner upgrades across platforms
  or require review of digest updates. Mitigation: maintain an explicit release
  and digest pair in one workflow environment.
- A published image with CVEs can be used while a fix is pending. Mitigation:
  preserve commit-SHA tags, reports, SBOM evidence, and explicit risk review;
  never represent unresolved findings as remediation.
- Removing runtime Docker Scout installation can surprise users who expect the
  CLI. Mitigation: document Docker Scout as an optional local tool and preserve
  the local scan script fallback.

## Migration Plan

1. Update the proposal and delta specs.
2. Pin the Dockerfile base digest and verify Dockerfile syntax.
3. Update the security workflow to use pinned Trivy and non-blocking image
   reporting.
4. Remove post-create Scout installation and stale environment output.
5. Rebuild and run the existing image scan and repository validation scripts.
6. Publish SHA and latest tags only after build and smoke validation succeeds.
7. Update `.devcontainer/SECURITY.md` to describe the actual non-blocking policy
   and remediation process.
