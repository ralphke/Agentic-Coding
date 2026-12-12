#!/usr/bin/env bash
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmp="$(mktemp -d)"
cleanup() {
  rm -f "$tmp/bin/docker" "$tmp/bin/wslc" "$tmp/engine.log" \
    "$tmp/.devcontainer/devcontainer-workflow.sh" "$tmp/.devcontainer/setup-wsl.sh" "$tmp/.devcontainer/devcontainer.json" \
    "$tmp/.devcontainer/devcontainer.json.bak" "$tmp/.devcontainer/devcontainer-wslc.json"
  rmdir "$tmp/bin" "$tmp/.devcontainer" "$tmp"
}
trap cleanup EXIT

mkdir "$tmp/bin" "$tmp/.devcontainer"
cp "$root/.devcontainer/devcontainer-workflow.sh" "$tmp/.devcontainer/"
cat > "$tmp/.devcontainer/setup-wsl.sh" <<'EOF'
#!/usr/bin/env bash
printf 'setup-wsl\n' >> "$ENGINE_LOG"
EOF
printf 'original\n' > "$tmp/.devcontainer/devcontainer.json"
printf 'wsl config\n' > "$tmp/.devcontainer/devcontainer-wslc.json"
cat > "$tmp/bin/docker" <<'EOF'
#!/usr/bin/env bash
printf 'docker %s\n' "$*" >> "$ENGINE_LOG"
EOF
cat > "$tmp/bin/wslc" <<'EOF'
#!/usr/bin/env bash
printf 'wslc %s\n' "$*" >> "$ENGINE_LOG"
if [[ "${FAIL_INSPECT:-0}" == 1 && "$1 $2" == "image inspect" ]]; then exit 1; fi
EOF
chmod +x "$tmp/bin/docker" "$tmp/bin/wslc"
export PATH="$tmp/bin:$PATH" ENGINE_LOG="$tmp/engine.log"
script="$tmp/.devcontainer/devcontainer-workflow.sh"

cd "$tmp/bin"
bash "$script" build test
DEVCONTAINER_ENGINE=wslc bash "$script" build-and-push test
grep -Fx 'docker build -f .devcontainer/Dockerfile -t ghcr.io/ralphke/agentic-coding-image:test .' "$ENGINE_LOG"
grep -Fx 'wslc build -f .devcontainer/Dockerfile -t ghcr.io/ralphke/agentic-coding-image:test .' "$ENGINE_LOG"
grep -Fx 'wslc image inspect ghcr.io/ralphke/agentic-coding-image:test' "$ENGINE_LOG"
grep -Fx 'wslc push ghcr.io/ralphke/agentic-coding-image:test' "$ENGINE_LOG"

if FAIL_INSPECT=1 DEVCONTAINER_ENGINE=wslc bash "$script" push missing; then
  echo "Missing image unexpectedly pushed" >&2
  exit 1
fi
if DEVCONTAINER_ENGINE=invalid bash "$script" build; then
  echo "Invalid engine unexpectedly accepted" >&2
  exit 1
fi

bash "$script" use-wslc
grep -Fx 'original' "$tmp/.devcontainer/devcontainer.json.bak"
grep -Fx 'wsl config' "$tmp/.devcontainer/devcontainer.json"
bash "$script" use-wslc
printf 'changed\n' > "$tmp/.devcontainer/devcontainer.json"
if bash "$script" use-wslc; then
  echo "Existing backup unexpectedly overwritten" >&2
  exit 1
fi
grep -Fx 'original' "$tmp/.devcontainer/devcontainer.json.bak"
grep -Fx 'changed' "$tmp/.devcontainer/devcontainer.json"

INSTALL_VSCODE_EXTENSIONS=1 bash "$script" setup-wsl
grep -Fx 'setup-wsl' "$ENGINE_LOG"
grep -Fq 'src/requirements-dev.txt' "$root/.devcontainer/post-create.sh"
grep -Fq 'pytest>=7.0.0' "$root/src/requirements-dev.txt"
grep -Fq 'libicu-dev' "$root/.devcontainer/setup-wsl.sh"
grep -Fq '"$HOME/.dotnet/dotnet" --info' "$root/.devcontainer/setup-wsl.sh"
grep -Fq 'export DOTNET_ROOT="$HOME/.dotnet"' "$root/.devcontainer/setup-wsl.sh"
grep -Fq 'dab --version >/dev/null 2>&1' "$root/.devcontainer/setup-wsl.sh"

grep -Eq '^FROM .+@sha256:[0-9a-f]{64}$' "$root/.devcontainer/Dockerfile"
grep -Fq 'apt-get upgrade -y' "$root/.devcontainer/Dockerfile"
grep -Fq 'rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*' "$root/.devcontainer/Dockerfile"
grep -Fq 'TRIVY_IMAGE: aquasec/trivy:0.77.0' "$root/.github/workflows/devcontainer-security.yml"
if grep -Fq -- '--exit-code 1' "$root/.github/workflows/devcontainer-security.yml"; then
  echo "Devcontainer Trivy scan unexpectedly blocks the workflow" >&2
  exit 1
fi
grep -Fq 'docker scout cves' "$root/.devcontainer/scan-cves.sh"
grep -Fq 'update-cves.sh' "$root/.devcontainer/scan-cves.sh"
grep -Fq -- '--dry-run' "$root/.devcontainer/update-cves.sh"
grep -Fq 'FixedVersion' "$root/.devcontainer/update-cves.sh"
grep -Fq 'SCOUT_VULNERABLE_COUNT' "$root/.devcontainer/update-cves.sh"
grep -Fq 'Scan devcontainer CVE findings' "$root/.github/workflows/workflow-improvement-loop.yml"
grep -Fq 'update-cves.sh' "$root/.github/workflows/workflow-improvement-loop.yml"
grep -Fq -- '--scout-report /dev/null' "$root/.github/workflows/workflow-improvement-loop.yml"
grep -Fq 'Devcontainer CVE evidence' "$root/.github/workflows/workflow-improvement-loop.yml"
grep -Fq 'Upload fast CVE report' "$root/.github/workflows/devcontainer-security.yml"
grep -Fq '${{ github.sha }}' "$root/.github/workflows/publish-devcontainer.yml"
grep -Fq 'ARG DOCKER_SCOUT_VERSION=1.30.0' "$root/.devcontainer/Dockerfile"
grep -Fq '/usr/local/lib/docker/cli-plugins/docker-scout' "$root/.devcontainer/Dockerfile"
grep -Fq 'sha256sum -c -' "$root/.devcontainer/Dockerfile"
grep -Fq 'docker-scout_${DOCKER_SCOUT_VERSION}_linux_' "$root/.devcontainer/Dockerfile"
grep -Fq '/usr/local/lib/docker/cli-plugins/docker-scout version' "$root/.devcontainer/Dockerfile"
grep -Fq 'aquasec/trivy:0.77.0' "$root/.github/workflows/devcontainer-security.yml"
grep -Fq 'aquasec/trivy:0.77.0' "$root/.github/workflows/workflow-improvement-loop.yml"

# Unavailable image/Trivy evidence must be reported as unavailable, never zero findings.
grep -Fq 'status=unavailable' "$root/.github/workflows/workflow-improvement-loop.yml"
grep -Fq 'CVE evidence was unavailable' "$root/.github/workflows/workflow-improvement-loop.yml"
grep -Fq 'not presented as zero findings' "$root/openspec/changes/harden-devcontainer-security/specs/devcontainer-security-hardening/spec.md"
grep -Fq 'CVE evidence is unavailable' "$root/.devcontainer/scan-cves.sh"

# Fixed-package remediation requires rebuild/rescan follow-up and no automatic mutation.
grep -Fq 'Fixed-package findings support post-scan updates' "$root/openspec/changes/harden-devcontainer-security/specs/devcontainer-security-hardening/spec.md"
grep -Fq 'package upgrade is included in a rebuild' "$root/openspec/changes/harden-devcontainer-security/specs/security-standards/spec.md"
grep -Fq 'resulting image scan is rerun' "$root/openspec/changes/harden-devcontainer-security/specs/security-standards/spec.md"
grep -Fq 'Package changes are not applied automatically' "$root/.github/workflows/workflow-improvement-loop.yml"

# linux-libc-dev exceptions must preserve reviewer, renewal, follow-up, and retained-package evidence.
grep -Fq 'linux-libc-dev' "$root/.devcontainer/SECURITY.md"
grep -Fq 'Renewal point:' "$root/.devcontainer/SECURITY.md"
grep -Fq 'Mandatory follow-up:' "$root/.devcontainer/SECURITY.md"
grep -Fq 'documented supported' "$root/.devcontainer/SECURITY.md"
python3 - "$root" <<'PY'
import yaml
import sys
from pathlib import Path

workflow_paths = (
    ".github/workflows/workflow-improvement-loop.yml",
    ".github/workflows/devcontainer-security.yml",
)

root = Path(sys.argv[1])
for workflow_path in workflow_paths:
    with (root / workflow_path).open("r", encoding="utf-8") as workflow_file:
        yaml.safe_load(workflow_file)
PY
if grep -Fq 'raw.githubusercontent.com/docker/scout-cli' "$root/.devcontainer/post-create.sh"; then
  echo "Post-create unexpectedly installs Docker Scout" >&2
  exit 1
fi
echo "Devcontainer workflow tests passed"
