#!/usr/bin/env python3

from __future__ import annotations

import json
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
UPDATE_CVES = ROOT / ".devcontainer" / "update-cves.sh"


class DevcontainerCveScenarioTests(unittest.TestCase):
    def run_update_cves(self, report: Path) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [
                "bash",
                str(UPDATE_CVES),
                "--report",
                str(report),
                "--scout-report",
                "/dev/null",
                "--dry-run",
            ],
            cwd=ROOT,
            capture_output=True,
            text=True,
            check=False,
        )

    def test_unavailable_trivy_report_does_not_report_zero_findings(self) -> None:
        missing_report = ROOT / "security-reports" / "does-not-exist.json"
        completed = self.run_update_cves(missing_report)

        self.assertNotEqual(completed.returncode, 0)
        self.assertIn("Trivy JSON report not found", completed.stderr)
        self.assertNotIn("Fixed-package candidates: 0", completed.stdout)
        self.assertNotIn("Unfixed HIGH/CRITICAL findings: 0", completed.stdout)

    def test_fixed_package_dry_run_preserves_unfixed_findings_without_mutation(self) -> None:
        report = {
            "Results": [
                {
                    "Type": "ubuntu",
                    "Vulnerabilities": [
                        {
                            "Severity": "HIGH",
                            "VulnerabilityID": "CVE-FIXED",
                            "PkgName": "openssl",
                            "FixedVersion": "3.0.13-0ubuntu1",
                        },
                        {
                            "Severity": "CRITICAL",
                            "VulnerabilityID": "CVE-UNFIXED",
                            "PkgName": "linux-libc-dev",
                            "FixedVersion": "",
                        },
                    ],
                }
            ]
        }

        with tempfile.TemporaryDirectory() as directory:
            report_path = Path(directory) / "trivy.json"
            report_path.write_text(json.dumps(report), encoding="utf-8")
            completed = self.run_update_cves(report_path)

        self.assertEqual(completed.returncode, 0, completed.stderr)
        self.assertIn("Fixed-package candidates: 1", completed.stdout)
        self.assertIn("openssl, fixed version: 3.0.13-0ubuntu1", completed.stdout)
        self.assertIn("Unfixed HIGH/CRITICAL findings: 1", completed.stdout)
        self.assertIn("linux-libc-dev (CRITICAL CVE-UNFIXED)", completed.stdout)
        self.assertIn("Dry run: no packages were changed.", completed.stdout)

    def test_fixed_package_scenario_requires_rebuild_and_rescan(self) -> None:
        dockerfile = (ROOT / ".devcontainer" / "Dockerfile").read_text(encoding="utf-8")
        security_spec = (
            ROOT
            / "openspec"
            / "changes"
            / "harden-devcontainer-security"
            / "specs"
            / "security-standards"
            / "spec.md"
        ).read_text(encoding="utf-8")

        self.assertIn("apt-get upgrade -y", dockerfile)
        self.assertIn("package upgrade is included in a rebuild", security_spec)
        self.assertIn("resulting image scan is rerun", security_spec)

    def test_linux_libc_dev_risk_review_requires_renewal_and_exception_controls(self) -> None:
        security = (ROOT / ".devcontainer" / "SECURITY.md").read_text(encoding="utf-8")
        spec = (
            ROOT
            / "openspec"
            / "changes"
            / "harden-devcontainer-security"
            / "specs"
            / "security-standards"
            / "spec.md"
        ).read_text(encoding="utf-8")

        for evidence in (
            "linux-libc-dev",
            "Review owner:",
            "Renewal point:",
            "Mandatory follow-up:",
        ):
            self.assertIn(evidence, security)
        self.assertIn("documented supported", security)
        self.assertIn("retained because removal would remove", spec)
        self.assertIn("renewed or removed only", spec)

    def test_pinned_scanners_are_runtime_invoked_with_expected_behavior(self) -> None:
        dockerfile = (ROOT / ".devcontainer" / "Dockerfile").read_text(encoding="utf-8")
        security_workflow = (
            ROOT / ".github" / "workflows" / "devcontainer-security.yml"
        ).read_text(encoding="utf-8")
        improvement_workflow = (
            ROOT / ".github" / "workflows" / "workflow-improvement-loop.yml"
        ).read_text(encoding="utf-8")

        self.assertIn("ARG DOCKER_SCOUT_VERSION=1.30.0", dockerfile)
        self.assertIn("sha256sum -c -", dockerfile)
        self.assertIn("/usr/local/lib/docker/cli-plugins/docker-scout version", dockerfile)
        self.assertIn("aquasec/trivy:0.77.0", security_workflow)
        self.assertIn("aquasec/trivy:0.77.0", improvement_workflow)
        self.assertIn("--exit-code 0", security_workflow)
        self.assertIn("--format json", improvement_workflow)


if __name__ == "__main__":
    unittest.main()
