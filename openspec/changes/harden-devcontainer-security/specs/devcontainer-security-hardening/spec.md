# Spec Delta

## Purpose

Defines the reproducible build and security-reporting behavior for the
development container without making image publication contingent on CVE fixes.

## ADDED Requirements

### Requirement: Devcontainer base image is immutable
The devcontainer build SHALL use a digest-pinned base image and SHALL keep all
build variants aligned to that same immutable base.

#### Scenario: Maintainer rebuilds the devcontainer
- **GIVEN** the maintainer rebuilds the devcontainer from the repository Dockerfile
- **WHEN** Docker resolves the base image
- **THEN** the FROM reference contains an immutable SHA256 digest
- **AND** build variants use the same base image digest

### Requirement: Package installation leaves no stale artifacts
The devcontainer build SHALL upgrade installed packages and SHALL remove
package-manager caches and temporary downloaded archives before completion.

#### Scenario: Package installation completes
- **GIVEN** package installation and package upgrades complete during a build
- **WHEN** the image is written
- **THEN** package-manager cache directories are absent
- **AND** temporary downloaded tool archives are absent

### Requirement: Vulnerability reports never block publication
The devcontainer publication process SHALL NOT fail because a vulnerability
scanner reports HIGH or CRITICAL findings.

#### Scenario: Published image contains unresolved findings
- **GIVEN** Trivy or Docker Scout reports HIGH or CRITICAL findings
- **WHEN** the publish workflow completes
- **THEN** the publish workflow succeeds if the image build succeeds
- **AND** scan reports remain available for manual or automated review

### Requirement: Published images support immutable traceability
The publish workflow SHALL tag successful devcontainer images by source commit
SHA in addition to the latest tag.

#### Scenario: Commit is published
- **GIVEN** a commit changes and successfully builds the devcontainer
- **WHEN** the publish workflow tags the image
- **THEN** the image is published with the commit SHA as a tag
- **AND** the latest tag is also refreshed

### Requirement: Security scanners use current pinned releases
Automated container scans SHALL use a reviewed scanner release and SHALL retain
machine-readable HIGH and CRITICAL findings.

#### Scenario: Scanner runs on a published image
- **GIVEN** a devcontainer image is available for scanning
- **WHEN** the security workflow runs
- **THEN** the workflow uses an explicitly pinned scanner release or digest
- **AND** JSON and SARIF reports include HIGH and CRITICAL findings

### Requirement: Fixed-package findings support post-scan updates
When a Trivy report contains a HIGH or CRITICAL finding with a fixed package
version, a maintainer SHALL be able to run a post-scan update script that
attempts the package upgrade while retaining findings that have no fixed version.

#### Scenario: Maintainer updates fixed CVE packages
- **GIVEN** Trivy has written a JSON report containing HIGH or CRITICAL findings
- **WHEN** the maintainer invokes the fixed-package update option
- **THEN** packages with a non-empty FixedVersion are eligible for apt upgrade
- **AND** findings without FixedVersion remain visible and unchanged

### Requirement: Retrospective reports include devcontainer CVE evidence
The scheduled workflow improvement loop SHALL rescan the latest published
devcontainer image and SHALL include CRITICAL, HIGH, fixed-package, and
unfixed-finding counts in the maintenance report.

#### Scenario: Weekly retrospective runs with a published image
- **GIVEN** the workflow improvement loop runs weekly or manually
- **WHEN** the latest devcontainer image is available
- **THEN** it runs a pinned Trivy scan
- **AND** it invokes `update-cves.sh --dry-run`
- **AND** the existing workflow improvement issue records fixed and unfixed findings
- **AND** package changes are not applied automatically

#### Scenario: Latest devcontainer image is unavailable
- **GIVEN** the workflow improvement loop runs
- **WHEN** the latest devcontainer image cannot be pulled or scanned
- **THEN** the report records CVE evidence as unavailable
- **AND** the report recommends investigating registry or scanner access
- **AND** the absence of evidence is not presented as zero findings
