# Proposal

## Why

The published devcontainer image is vulnerable to operating-system and
language/toolchain CVEs because the build does not consistently pin its base
image, refreshes packages without a strong reproducibility path, and uses an
old Trivy scanner image. The repository needs a repeatable build and gate that
proves the published image is based on a patched, pinned digest and is scanned
with a current vulnerability database.

## What Changes

- Pin the devcontainer base image to an immutable amd64 digest and keep build
  variants aligned.
- Upgrade all installed operating-system packages during image construction,
  remove package-manager caches, and remove post-create installers that add
  unnecessary or unbounded risk.
- Replace the floating `latest`-style tool and runtime selections where
  practical with explicit versions that can be reviewed and updated.
- Upgrade the Trivy scanner in CI to a current pinned release/digest and make
  the image HIGH/CRITICAL scan report complete and machine-readable.
- Publish immutable SHA-tagged images and add image/package verification that
  does not prevent an otherwise valid devcontainer image from being published.
- Update security documentation to match the actual build and scan behavior.

## Capabilities

### New Capabilities

- `devcontainer-security-hardening`: The devcontainer build, publish, and scan
  lifecycle must use immutable dependencies and retain actionable HIGH or
  CRITICAL vulnerability evidence without blocking publication.

### Modified Capabilities

- `security-standards`: Container image scanning becomes an explicit,
  persistent reporting and risk-review requirement for the devcontainer
  security domain.

## Impact

- `.devcontainer/Dockerfile`
- `.devcontainer/devcontainer.json` and build-related configuration variants
- `.devcontainer/features/workshop-tools/install.sh`
- `.devcontainer/post-create.sh`
- `.github/workflows/devcontainer-security.yml`
- `.github/workflows/publish-devcontainer.yml`
- `.github/workflows/workflow-improvement-loop.yml`
- `.devcontainer/SECURITY.md`

## Scope

- Reproducible base-image and feature resolution.
- Removal of unnecessary packages and stale downloaded artifacts.
- Current Trivy scanning for HIGH and CRITICAL findings.
- Continuous reporting and risk review for vulnerable devcontainer images.
- Keeping publication available when a fix is not yet viable.
- SHA-tagged and latest-tag image publication.
- Focused CI and script validation for the remediation.

## Out of Scope

- Rewriting the workshop application or changing its curriculum.
- Eliminating every LOW or MEDIUM CVE or every unresolved HIGH/CRITICAL CVE
  with no fixed package or supported upgrade path.
- Blocking image publication solely because HIGH or CRITICAL CVEs are present.
- Treating a CVE as fully remediated without a package fix or release upgrade.
- Replacing Docker or the devcontainer with a distroless runtime.
- Adding runtime application services or production deployment infrastructure.

## Scenarios

- GIVEN a maintainer rebuilds the devcontainer with the pinned base digest,
  WHEN package upgrades run,
  THEN the build includes patched OS packages and no stale package index or
  downloaded installer archives.
- GIVEN a Trivy scan finds an unaccepted CRITICAL or HIGH CVE,
  WHEN the security gate runs,
  THEN the image remains publishable and the report is retained for remediation.
- GIVEN the devcontainer publishes successfully,
  WHEN an image is referenced,
  THEN users can select an immutable SHA tag rather than relying only on
  `latest`.
- GIVEN no fixed upgrade exists for a reported CVE,
  WHEN the reviewer evaluates it,
  THEN the finding remains visible and cannot be silently removed by a
  broad-scope ignore rule.

## Acceptance Criteria

- [ ] The Dockerfile base image is digest-pinned and the digest is used in the
  same way by every build variant.
- [ ] The Trivy scanner workflow uses a current, pinned release/digest and is
  produces complete HIGH and CRITICAL findings with the published report
  available for review.
- [ ] The published image is tagged by both `latest` and the source commit SHA.
- [ ] Package-manager caches and temporary downloaded archives are removed after
  build-time installation.
- [ ] The linked devcontainer security workflow reports HIGH/CRITICAL findings
  without making publication a scan gate; Docker Scout remains informational.
- [x] The workflow improvement loop includes pinned CVE scan counts and
  fixed/unfixed package candidates without applying package changes
  automatically.
- [x] Focused validation confirms valid JSON/YAML and image/security script syntax.

## UX Applicability

```json
{
  "required": false,
  "reason": "This change modifies container build, package, and security workflow behavior only; it does not change any visual interface."
}
```

## Build / Buy / Vibe

Build in-house with existing Docker, Trivy, GitHub Actions, and devcontainer
features. No third-party security platform or paid service is required.

## Legal / IP Notes

No PII, regulated data, external user content, or sensitive application data is
introduced. Dependency and scanner provenance remain subject to third-party
licenses and should continue to be inventoryable through the image SBOM.
