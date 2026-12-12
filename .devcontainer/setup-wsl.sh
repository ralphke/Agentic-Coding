#!/usr/bin/env bash

set -euo pipefail

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script supports Ubuntu Linux, including Ubuntu WSL." >&2
  exit 1
fi

if [[ ${EUID} -eq 0 ]]; then
  echo "Run this script as your normal WSL user, not as root." >&2
  exit 1
fi

. /etc/os-release
if [[ "${ID:-}" != "ubuntu" ]]; then
  echo "Unsupported Linux distribution: ${PRETTY_NAME:-unknown}. This script supports Ubuntu." >&2
  exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
  echo "sudo is required. Install it and rerun this script." >&2
  exit 1
fi

export DEBIAN_FRONTEND=noninteractive
export PATH="$HOME/.local/bin:$HOME/.dotnet:$HOME/.dotnet/tools:$HOME/.aspire/bin:$PATH"
export DOTNET_ROOT="$HOME/.dotnet"
export DOTNET_ROLL_FORWARD=Major

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

ARCH="$(dpkg --print-architecture)"
case "$(uname -m)" in
  x86_64) GO_ARCH="amd64"; COPILOT_ARCH="x64" ;;
  aarch64|arm64) GO_ARCH="arm64"; COPILOT_ARCH="arm64" ;;
  *)
    echo "Unsupported CPU architecture: $(uname -m)" >&2
    exit 1
    ;;
esac

download() {
  curl -fsSL --retry 3 "$1" -o "$2"
}

install_prerequisites() {
  echo "==> Installing base packages..."
  sudo apt-get update
  sudo apt-get install -y --no-install-recommends \
    apt-transport-https \
    build-essential \
    bubblewrap \
    ca-certificates \
    curl \
    git \
    gnupg \
    jq \
    libgssapi-krb5-2 \
    libicu-dev \
    libssl3 \
    lsb-release \
    locales \
    potrace \
    python3-pil \
    rsync \
    unzip \
    wget \
    zlib1g
}

configure_shell_path() {
  local shell_config
  for shell_config in "$HOME/.profile" "$HOME/.bashrc"; do
    if grep -qF '# Agentic-Coding WSL toolchain' "$shell_config" 2>/dev/null; then
      continue
    fi

    cat >> "$shell_config" <<'EOF'

# Agentic-Coding WSL toolchain
export PATH="$HOME/.local/bin:$HOME/.dotnet:$HOME/.dotnet/tools:$HOME/.aspire/bin:$PATH"
export DOTNET_ROOT="$HOME/.dotnet"
export DOTNET_ROLL_FORWARD=Major
EOF
  done
}

install_python() {
  if command -v python3.14 >/dev/null 2>&1; then
    echo "==> Python 3.14 is already installed."
    return
  fi

  echo "==> Installing Python 3.14..."
  if ! command -v uv >/dev/null 2>&1; then
    download https://astral.sh/uv/install.sh "$TMP_DIR/install-uv.sh"
    UV_INSTALL_DIR="$HOME/.local/bin" sh "$TMP_DIR/install-uv.sh"
  fi

  uv python install 3.14
  PYTHON314="$(uv python find 3.14)"
  mkdir -p "$HOME/.local/bin"
  ln -sf "$PYTHON314" "$HOME/.local/bin/python3.14"
}

install_node() {
  if command -v node >/dev/null 2>&1 \
    && node -e 'process.exit(Number(process.versions.node.split(".")[0]) >= 22 ? 0 : 1)' 2>/dev/null; then
    echo "==> Node.js LTS is already installed."
  else
    echo "==> Installing Node.js LTS..."
    download https://deb.nodesource.com/setup_lts.x "$TMP_DIR/setup-node.sh"
    sudo -E bash "$TMP_DIR/setup-node.sh"
    sudo apt-get install -y nodejs
  fi

  mkdir -p "$HOME/.local/bin"
  npm config set prefix "$HOME/.local"
}

install_dotnet() {
  echo "==> Installing .NET 8 and .NET 10 SDKs..."
  download https://dot.net/v1/dotnet-install.sh "$TMP_DIR/dotnet-install.sh"
  bash "$TMP_DIR/dotnet-install.sh" --channel 8.0 --install-dir "$HOME/.dotnet"
  bash "$TMP_DIR/dotnet-install.sh" --channel 10.0 --install-dir "$HOME/.dotnet"
  mkdir -p "$HOME/.local/bin"
  ln -sf "$HOME/.dotnet/dotnet" "$HOME/.local/bin/dotnet"
  if ! "$HOME/.dotnet/dotnet" --info >/dev/null 2>&1; then
    echo "The installed .NET SDK cannot start. Check the Ubuntu runtime dependencies." >&2
    exit 1
  fi
}

install_docker_cli() {
  echo "==> Installing Docker CLI, Buildx, and Compose..."
  sudo install -m 0755 -d /etc/apt/keyrings
  download https://download.docker.com/linux/ubuntu/gpg "$TMP_DIR/docker.asc"
  sudo install -m 0644 "$TMP_DIR/docker.asc" /etc/apt/keyrings/docker.asc
  echo "deb [arch=${ARCH} signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${UBUNTU_CODENAME:-${VERSION_CODENAME}} stable" \
    | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y docker-ce-cli docker-buildx-plugin docker-compose-plugin

  case "${ARCH}" in
    amd64)
      SCOUT_SHA256="bd8d24896d2aa0f9e01d25830ac53cfd416a3254f8fbfce2cb10bcd7a1afe152"
      ;;
    arm64)
      SCOUT_SHA256="4396c268e310d692e2f1aeb41945e7acbb1829e0ab3d938f0bc9304de70cffaf"
      ;;
  esac

  local scout_version="1.30.0"
  local scout_tarball="$TMP_DIR/docker-scout.tar.gz"
  download \
    "https://github.com/docker/scout-cli/releases/download/v${scout_version}/docker-scout_${scout_version}_linux_${GO_ARCH}.tar.gz" \
    "$scout_tarball"
  echo "${SCOUT_SHA256}  ${scout_tarball}" | sha256sum -c -
  tar -C "$TMP_DIR" -xzf "$scout_tarball"
  sudo install -m 0755 -d /usr/local/lib/docker/cli-plugins
  sudo install -m 0755 "$TMP_DIR/docker-scout" /usr/local/lib/docker/cli-plugins/docker-scout
}

install_azure_cli() {
  echo "==> Installing Azure CLI and Bicep..."
  sudo install -m 0755 -d /etc/apt/keyrings
  download https://packages.microsoft.com/keys/microsoft.asc "$TMP_DIR/microsoft.asc"
  gpg --dearmor --yes -o "$TMP_DIR/microsoft.gpg" "$TMP_DIR/microsoft.asc"
  sudo install -m 0644 "$TMP_DIR/microsoft.gpg" /etc/apt/keyrings/microsoft.gpg
  echo "deb [arch=${ARCH} signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ ${UBUNTU_CODENAME:-${VERSION_CODENAME}} main" \
    | sudo tee /etc/apt/sources.list.d/azure-cli.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y azure-cli
  az bicep install
}

install_github_cli() {
  echo "==> Installing GitHub CLI..."
  sudo install -m 0755 -d /etc/apt/keyrings
  download https://cli.github.com/packages/githubcli-archive-keyring.gpg "$TMP_DIR/githubcli.gpg"
  sudo install -m 0644 "$TMP_DIR/githubcli.gpg" /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=${ARCH} signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y gh
}

install_trivy() {
  echo "==> Installing Trivy..."
  sudo install -m 0755 -d /etc/apt/keyrings
  download https://aquasecurity.github.io/trivy-repo/deb/public.key "$TMP_DIR/trivy.asc"
  gpg --dearmor --yes -o "$TMP_DIR/trivy.gpg" "$TMP_DIR/trivy.asc"
  sudo install -m 0644 "$TMP_DIR/trivy.gpg" /usr/share/keyrings/trivy.gpg
  echo "deb [signed-by=/usr/share/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" \
    | sudo tee /etc/apt/sources.list.d/trivy.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y --no-install-recommends trivy
}

install_go_and_pebble() {
  local go_version="1.27.4"
  local go_tarball="$TMP_DIR/go.tar.gz"
  local pebble_version="1.33.2"
  local pebble_sha256="41fbb1268e1a1640fc117db87bdcf0ae5a717d20c445b6c9228c2fb557f3f315"
  local pebble_tarball="$TMP_DIR/pebble.tar.gz"

  echo "==> Installing Go ${go_version}..."
  if [[ "${ARCH}" == "amd64" ]]; then
    local go_sha256="7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840"
    download "https://go.dev/dl/go${go_version}.linux-amd64.tar.gz" "$go_tarball"
    echo "${go_sha256}  ${go_tarball}" | sha256sum -c -
  else
    download "https://go.dev/dl/go${go_version}.linux-${GO_ARCH}.tar.gz" "$go_tarball"
    download "https://go.dev/dl/go${go_version}.linux-${GO_ARCH}.tar.gz.sha256" "$TMP_DIR/go.tar.gz.sha256"
    echo "$(cat "$TMP_DIR/go.tar.gz.sha256")  ${go_tarball}" | sha256sum -c -
  fi
  sudo rm -rf /usr/local/go
  sudo tar -C /usr/local -xzf "$go_tarball"
  sudo ln -sf /usr/local/go/bin/go /usr/local/bin/go

  echo "==> Building Pebble ${pebble_version}..."
  download "https://github.com/canonical/pebble/archive/refs/tags/v${pebble_version}.tar.gz" "$pebble_tarball"
  echo "${pebble_sha256}  ${pebble_tarball}" | sha256sum -c -
  mkdir -p "$TMP_DIR/pebble-src"
  tar -C "$TMP_DIR/pebble-src" -xzf "$pebble_tarball" --strip-components=1
  (
    cd "$TMP_DIR/pebble-src"
    GOTOOLCHAIN=local /usr/local/go/bin/go build -trimpath -o "$TMP_DIR/pebble" ./cmd/pebble
  )
  sudo install -m 0755 "$TMP_DIR/pebble" /usr/bin/pebble
}

install_workshop_clis() {
  echo "==> Installing Data API Builder..."
  if ! dotnet tool list --global | grep -q '^microsoft.dataapibuilder '; then
    dotnet tool install --global microsoft.dataapibuilder
  else
    dotnet tool update --global microsoft.dataapibuilder
  fi
  if ! dab --version >/dev/null 2>&1; then
    echo "Data API Builder was installed but cannot locate the .NET runtime." >&2
    exit 1
  fi

  echo "==> Installing Aspire CLI..."
  download https://aspire.dev/install.sh "$TMP_DIR/install-aspire.sh"
  bash "$TMP_DIR/install-aspire.sh"

  echo "==> Installing GitHub Copilot CLI..."
  download \
    "https://github.com/github/copilot-cli/releases/latest/download/copilot-linux-${COPILOT_ARCH}.tar.gz" \
    "$TMP_DIR/copilot.tar.gz"
  tar -xzf "$TMP_DIR/copilot.tar.gz" -C "$TMP_DIR"
  install -m 0755 "$TMP_DIR/copilot" "$HOME/.local/bin/copilot"

  echo "==> Installing OpenSpec CLI..."
  npm install --global @fission-ai/openspec@latest
}

install_vscode_extensions() {
  if [[ "${INSTALL_VSCODE_EXTENSIONS:-0}" != "1" ]] || ! command -v code >/dev/null 2>&1; then
    return
  fi

  echo "==> Installing VS Code extensions..."
  local extensions=(
    ms-vscode-remote.remote-containers
    ms-python.python
    ms-python.pylance
    ms-python.vscode-pylance
    ms-dotnettools.csdevkit
    ms-dotnettools.csharp
    ms-toolsai.jupyter
    aspire.aspire
    humao.rest-client
    ms-azuretools.vscode-docker
    github.copilot
    github.copilot-chat
    GitHub.vscode-pull-request-github
  )
  for extension in "${extensions[@]}"; do
    code --install-extension "$extension" --force
  done
}

install_prerequisites
configure_shell_path
install_python
install_node
install_dotnet
install_docker_cli
install_azure_cli
install_github_cli
install_trivy
install_go_and_pebble
install_workshop_clis
install_vscode_extensions

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
echo "==> Creating the repository Python environment..."
bash "$REPO_ROOT/.devcontainer/post-create.sh"

echo
echo "Ubuntu setup complete."
echo "Verification:"
echo "  Python: $("$REPO_ROOT/.venv-linux/bin/python" --version)"
echo "  pytest: $("$REPO_ROOT/.venv-linux/bin/python" -m pytest --version)"
echo "Open a new shell so all PATH changes are available, then run:"
echo "  source .venv-linux/bin/activate"
echo "Docker CLI is installed; a Docker daemon must be running separately."
echo "Authenticate CLI tools with: gh auth login, az login, and copilot login"
