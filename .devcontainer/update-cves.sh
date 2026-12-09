#!/usr/bin/env bash
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPORT="$SCRIPT_DIR/security-reports/trivy-report.json"
SCOUT_REPORT="$SCRIPT_DIR/security-reports/scout-report.json"
DRY_RUN=false

usage() {
  cat <<'EOF'
Usage: bash .devcontainer/update-cves.sh [--report PATH] [--scout-report PATH] [--dry-run]

Reads Trivy JSON and optional Docker Scout evidence, then upgrades apt packages
with available fixes. Docker Scout is used as confirmation for an OS package
upgrade; Trivy FixedVersion data is used for package-specific recommendations.
EOF
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --report)
      [[ $# -ge 2 ]] || { echo "Missing value for --report" >&2; exit 2; }
      REPORT="$2"
      shift 2
      ;;
    --scout-report)
      [[ $# -ge 2 ]] || { echo "Missing value for --scout-report" >&2; exit 2; }
      SCOUT_REPORT="$2"
      shift 2
      ;;
    --dry-run)
      DRY_RUN=true
      shift
      ;;
    --help|-h)
      usage
      exit 0
      ;;
    *)
      echo "Unknown argument: $1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is required to read scanner reports." >&2
  exit 1
fi
if [[ ! -f "$REPORT" ]]; then
  echo "Trivy JSON report not found: $REPORT" >&2
  echo "Run bash .devcontainer/scan-cves.sh --trivy first." >&2
  exit 1
fi

PYTHON_OUTPUT="$(python3 - "$REPORT" "$SCOUT_REPORT" <<'PY'
import json
import re
import sys

trivy_path = sys.argv[1]
scout_path = sys.argv[2]

try:
    with open(trivy_path, "r", encoding="utf-8") as handle:
        raw_report = handle.read()
    json_start = raw_report.find("{")
    if json_start < 0:
        raise json.JSONDecodeError("no JSON object found", raw_report, 0)
    trivy = json.JSONDecoder().raw_decode(raw_report[json_start:])[0]
except (OSError, json.JSONDecodeError) as exc:
    print(f"invalid_trivy\t{exc}")
    raise SystemExit(1)

fixed = {}
unfixed = set()
for result in trivy.get("Results") or []:
    result_type = str(result.get("Type") or "").lower()
    if result_type not in ("ubuntu", "debian"):
        continue
    for vulnerability in result.get("Vulnerabilities") or []:
        severity = vulnerability.get("Severity")
        if severity not in ("CRITICAL", "HIGH"):
            continue
        cve = vulnerability.get("VulnerabilityID", "UNKNOWN")
        package = vulnerability.get("PkgName", "UNKNOWN")
        fixed_version = vulnerability.get("FixedVersion")
        if isinstance(fixed_version, str) and fixed_version.strip():
            fixed[package] = fixed_version.strip()
        else:
            unfixed.add((package, cve, severity))

scout_vulnerable = 0
if scout_path and __import__("os").path.isfile(scout_path):
    try:
        text = open(scout_path, "r", encoding="utf-8").read()
        match = re.search(r"Detected\s+(\d+)\s+vulnerable packages", text)
        if match:
            scout_vulnerable = int(match.group(1))
    except OSError:
        pass

print("TRIVY_FIXED_COUNT=" + str(len(fixed)))
for package, fixed_version in sorted(fixed.items()):
    print("FIXED\t" + package + "\t" + fixed_version)
print("UNFIXED_COUNT=" + str(len(unfixed)))
for package, cve, severity in sorted(unfixed):
    print("UNFIXED\t" + package + "\t" + cve + "\t" + severity)
print("SCOUT_VULNERABLE_COUNT=" + str(scout_vulnerable))
PY
)" || exit 1

declare -A FIXED_PACKAGES=()
UNFIXED_ROWS=()
SCOUT_VULNERABLE_COUNT=0

echo "CVE package update report"
echo "Trivy report: $REPORT"
echo "Docker Scout report: $SCOUT_REPORT"

while IFS= read -r line; do
  case "$line" in
    TRIVY_FIXED_COUNT=*)
      echo "Fixed-package candidates: ${line#*=}"
      ;;
    UNFIXED_COUNT=*)
      echo "Unfixed HIGH/CRITICAL findings: ${line#*=}"
      ;;
    SCOUT_VULNERABLE_COUNT=*)
      SCOUT_VULNERABLE_COUNT="${line#*=}"
      echo "Docker Scout vulnerable packages: $SCOUT_VULNERABLE_COUNT"
      ;;
    FIXED$'\t'*)
      IFS=$'\t' read -r _ package fixed_version <<<"$line"
      FIXED_PACKAGES["$package"]="$fixed_version"
      echo "  Fixed: $package, fixed version: $fixed_version"
      ;;
    UNFIXED$'\t'*)
      IFS=$'\t' read -r _ package cve severity <<<"$line"
      UNFIXED_ROWS+=("$severity $cve: $package")
      echo "  Unfixed: $package ($severity $cve)"
      ;;
  esac
done <<<"$PYTHON_OUTPUT"

if [[ ${#FIXED_PACKAGES[@]} -eq 0 && "$SCOUT_VULNERABLE_COUNT" -eq 0 ]]; then
  echo "No fixed-package candidates or Docker Scout vulnerable packages were found."
  exit 0
fi
if [[ "$DRY_RUN" == true ]]; then
  echo "Dry run: no packages were changed."
  exit 0
fi
if ! command -v apt-get >/dev/null 2>&1; then
  echo "apt-get is not available; no packages were changed." >&2
  exit 1
fi

APT=(apt-get)
if [[ "$(id -u)" -ne 0 ]]; then
  if command -v sudo >/dev/null 2>&1; then
    APT=(sudo -A apt-get)
  else
    echo "Package updates require root or sudo." >&2
    exit 1
  fi
fi

echo "Refreshing package indexes..."
"${APT[@]}" update || exit 1

failures=0
successes=0

for package in "${!FIXED_PACKAGES[@]}"; do
  fixed_version="${FIXED_PACKAGES[$package]}"
  echo "Updating $package (reported fixed version: $fixed_version)..."

  if [[ "$fixed_version" != *,* ]] && \
      "${APT[@]}" install -y --only-upgrade --no-install-recommends "$package=$fixed_version"; then
    successes=$((successes + 1))
    continue
  fi

  if "${APT[@]}" install -y --only-upgrade --no-install-recommends "$package"; then
    successes=$((successes + 1))
  else
    failures=$((failures + 1))
    echo "Unable to upgrade $package; leaving it unchanged." >&2
  fi
done

if [[ "$SCOUT_VULNERABLE_COUNT" -gt 0 ]]; then
  echo "Docker Scout confirms vulnerable apt packages; applying available OS upgrades..."
  if "${APT[@]}" upgrade -y --with-new-pkgs --no-install-recommends; then
    successes=$((successes + 1))
  else
    failures=$((failures + 1))
    echo "Docker Scout apt upgrade failed." >&2
  fi
fi

"${APT[@]}" clean || true
echo "Package update complete: $successes upgrade actions succeeded, $failures failed."
[[ "$failures" -eq 0 ]]
