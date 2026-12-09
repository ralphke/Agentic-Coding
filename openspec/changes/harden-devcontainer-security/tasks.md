# Tasks

## 1. Reproducible Base and Build

- [x] 1.1 Pin `.devcontainer/Dockerfile` to the reviewed immutable Ubuntu
  devcontainer base digest.
- [x] 1.2 Verify apt package upgrade and cache cleanup cover both Docker build
  package operations and the workshop-tools feature.
- [x] 1.3 Align all active devcontainer build variants to the same base and
  package-upgrade behavior.
- [x] 1.4 Remove post-create Docker Scout installation and stale Scout environment
  reporting if it is not used by local workflows.

## 2. Security Scan Policy

- [x] 2.1 Replace the old Trivy image in
  `.github/workflows/devcontainer-security.yml` with a reviewed pinned
  release/digest.
- [x] 2.2 Remove HIGH/CRITICAL publication or workflow blocking for the fast
  Trivy image scan.
- [x] 2.3 Preserve JSON and SARIF reports plus the human-readable summary for
  HIGH and CRITICAL findings.
- [x] 2.4 Keep Docker Scout non-blocking and document that it is informational
  evidence rather than a gate.
- [x] 2.5 Preserve the commit-SHA and latest GHCR publication tags without
  coupling publication success to CVE severity.

## 3. Documentation and Validation

- [x] 3.1 Update `.devcontainer/SECURITY.md` to match immutable build references,
  scanner pinning, and non-blocking publication.
- [x] 3.2 Add or update focused workflow/script tests for digest pinning,
  non-blocking CVE policy, and commit-SHA publication.
- [x] 3.3 Validate devcontainer JSON, Dockerfile/build syntax, shell scripts,
  OpenSpec delta specs, and repository CI checks.
- [x] 3.4 Capture the rebuilt image scan result and compare HIGH/CRITICAL counts
  against the 40-CVE baseline without claiming zero findings where fixes are
  unavailable.
- [x] 3.5 Add fixed-package remediation after Trivy scans, preserve unfixed
  findings, and document/dry-run the update path.
- [x] 3.6 Feed pinned Trivy findings and `update-cves.sh --dry-run` package
  recommendations into the scheduled workflow improvement issue, retain JSON
  evidence as a workflow artifact, and do not apply package changes
  automatically.
- [x] 3.7 Add deterministic scenario tests for unavailable scanner evidence,
  rebuild/rescan fixed-package remediation, linux-libc-dev risk review
  renewal/exception handling, and pinned Docker Scout/Trivy runtime behavior.
