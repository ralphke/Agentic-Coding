# Spec Delta

## ADDED Requirements

### Requirement: Devcontainer findings require explicit risk handling
Development-container HIGH and CRITICAL findings SHALL be reported but SHALL
NOT automatically block image publication. A finding with no viable fix SHALL
remain visible until a patch or supported upgrade is available.

#### Scenario: Unfixed critical CVE remains in the base image
- **GIVEN** a scanner reports a CRITICAL CVE with no viable fixed package
- **WHEN** the repository publishes the devcontainer image
- **THEN** publication succeeds
- **AND** the finding is included in the security report
- **AND** the finding cannot be hidden by an unconditional broad ignore rule

#### Scenario: Patched package is available
- **GIVEN** a HIGH or CRITICAL CVE has an available fixed package
- **WHEN** the maintainer updates the devcontainer
- **THEN** the package upgrade is included in a rebuild
- **AND** the resulting image scan is rerun before further risk review

#### Scenario: Ubuntu kernel headers have no fixed package
- **GIVEN** Ubuntu 26.04 reports HIGH or CRITICAL CVEs for
  `linux-libc-dev` with no fixed package or newer repository candidate
- **WHEN** the maintainer conducts a devcontainer risk review
- **THEN** the findings remain visible in Docker Scout and Trivy reports
- **AND** the review records the maintainer, review date, renewal point, package
  state, impact, and mandatory follow-up
- **AND** the package is retained because removal would remove the native
  development toolchain
- **AND** the warning is renewed or removed only after package remediation or
  a documented supported exception is verified
