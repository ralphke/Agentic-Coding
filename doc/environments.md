# Workshop Environments

This document describes the target runtimes, participant device matrix, and how to get a fully configured development environment running on any supported device.

---

## Target runtimes

| Runtime | Version | Purpose |
|---------|---------|---------|
| Python | 3.14 (latest) | Scripting exercises, data exercises, agentic tooling |
| .NET | 10.0 (latest) | Web API and service exercises |
| .NET Aspire | bundled with .NET 10 workload | Multi-service orchestration and dashboard |
| Data API Builder (DAB) | latest | REST/GraphQL API generation from database schemas |
| Docker | host Docker Desktop | Container runtime for Aspire sidecars and DAB |

### About the tools

**Python 3.14** — latest stable release. All environments (Windows `.venv` and Linux `.venv-linux`) use Python 3.14.x for consistency. Used for scripting-style exercises and agentic automation examples.

**[.NET 10](https://dotnet.microsoft.com/download/dotnet/10.0)** — latest LTS-track release. Used for ASP.NET Web API exercises and Aspire orchestration.

**[.NET Aspire](https://learn.microsoft.com/dotnet/aspire/get-started/aspire-overview)** — a .NET workload for building cloud-native, observable, production-ready distributed applications. Provides a developer dashboard, service discovery, and container orchestration for local development.

**[Data API Builder (DAB)](https://learn.microsoft.com/azure/data-api-builder/overview)** — turns a database schema into a REST and GraphQL API with zero hand-written boilerplate. Install: `dotnet tool install --global microsoft.dataapibuilder`.

---

## Participant device matrix

| Device | Path | Docker | Devcontainer support |
|--------|------|--------|----------------------|
| macOS (Apple Silicon or Intel) | Local + devcontainer | [Docker Desktop for Mac](https://www.docker.com/products/docker-desktop/) | ✅ via VS Code Insiders |
| Windows 11 | Local + devcontainer | Docker Desktop (WSL2 backend) or WSL containers (`wslc`) | ✅ via VS Code Insiders |
| GitHub Codespaces | Browser or VS Code | Built-in (no install) | ✅ automatic |

The Docker and Codespaces paths use `.devcontainer/devcontainer.json`. The optional Windows WSL container template uses the same workshop features without the Docker socket.

## Choosing an environment

Choose based on how much isolation, reproducibility, and machine-wide tool
sharing you need.

| Environment | Best for | Disk and isolation | How to start |
|-------------|----------|--------------------|--------------|
| Docker devcontainer | The default local and cross-platform workflow | Separate image and container layers; isolated from host tools | Open the repository and choose **Dev Containers: Reopen in Container** |
| Native Ubuntu WSL | Reusing SDKs and CLIs across repositories with little container overhead | Tools are shared WSL-wide; only Python dependencies in `.venv-linux` are repository-local | Run `bash .devcontainer/devcontainer-workflow.sh setup-wsl` |
| WSL container (`wslc`) | Windows users who want devcontainer isolation without Docker Desktop | Separate WSL container; no host Docker socket by default | Run `bash .devcontainer/devcontainer-workflow.sh use-wslc`, then rebuild |
| GitHub Codespaces | A ready-to-use cloud environment without local setup | Repository-specific cloud container with normal Codespaces storage | Choose **Code → Codespaces → Create codespace** |
| Azure Ubuntu VM | A persistent remote Linux workstation | VM disk is shared across its repositories; no container image unless used by a project | Provision the VM, clone the repository, and run the `setup-wsl` workflow |

For a personal Windows development machine, native Ubuntu WSL is usually the
simplest choice when shared tool versions are acceptable. Prefer a
devcontainer or WSL container when exact reproducibility and isolation between
repositories matter more than avoiding a container image. Native installation
normally uses less disk than a separate container because repository tools can
share the same installed runtimes, but the actual difference depends on whether
the machine already contains reusable container layers.

All container paths still need a separate Docker-compatible daemon for
workloads that launch sidecars. The default Docker devcontainer and Codespaces
configuration provide this integration; the WSL container configuration does
not.

---

## Quick start: devcontainer (recommended for Mac and Windows 11)

### Prerequisites

- [VS Code Insiders](https://code.visualstudio.com/insiders/) installed
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and **running**, or use the Windows WSL containers alternative below
- [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers) installed in VS Code Insiders
- This repository cloned locally

### Steps

1. Open VS Code Insiders and open the cloned repository folder.
2. When prompted **"Reopen in Container"**, click it. If the prompt doesn't appear, run `Dev Containers: Reopen in Container` from the Command Palette (`Ctrl+Shift+P` / `Cmd+Shift+P`).
3. VS Code builds the container (first run takes a few minutes — subsequent opens are instant).
4. The post-create script runs automatically:
   - Installs `.NET Aspire` workload
   - Installs `dab` (Data API Builder) globally
   - Installs the `openspec` CLI with Node.js LTS
   - Prints a version summary in the terminal
5. Open a new terminal and verify:

   ```bash
   python3 --version    # Python 3.14.x
   dotnet --version     # 10.0.x
   dab --version        # Data API Builder x.x.x
   openspec --version   # OpenSpec CLI x.x.x
   docker version       # host Docker via socket
   ```

### Windows alternative: WSL containers without Docker Desktop

1. Install or update WSL until `wslc --version` works. Install a recent Dev Containers extension with WSL container support. See [Microsoft's WSL container guidance](https://learn.microsoft.com/windows/wsl/wsl-container).
2. From Git Bash at the repository root, run `bash .devcontainer/devcontainer-workflow.sh use-wslc`. This backs up the active configuration; move an existing `.devcontainer/devcontainer.json.bak` first.
3. In Windows VS Code settings, set **Dev Containers: Docker Path** (`dev.containers.dockerPath`) to `wslc`, then run **Dev Containers: Rebuild Container**. Verify it appears in `wslc list`.
4. To return to Docker, restore `.devcontainer/devcontainer.json.bak` and change the Docker Path setting back to `docker`.

The WSL configuration does not mount a Docker socket. Docker CLI/Scout, Compose, Testcontainers and Aspire workloads that launch container sidecars require a separate Docker-compatible runtime; they are not provided by `wslc` inside the devcontainer. Other workshop features and post-create setup remain available. See [the workflow guide](../.devcontainer/WORKFLOW.md) for building and pushing images with `wslc`.

### Direct Ubuntu/WSL setup

To install the workshop toolchain directly in an Ubuntu WSL distribution, run:

```bash
bash .devcontainer/devcontainer-workflow.sh setup-wsl
```

The idempotent bootstrap installs the runtimes and CLI tools declared by the
devcontainer, then runs [post-create.sh](../.devcontainer/post-create.sh) to
create `.venv-linux`. The requirements file installs `pytest` in that
repository-local environment. Docker CLI, Buildx, Compose, and Scout are
installed, but a Docker-compatible daemon must still be supplied separately,
such as Docker Desktop with WSL integration enabled.

The system prerequisites include ICU so .NET-based commands such as Data API
Builder can initialize globalization support on minimal Ubuntu installations.
The setup also persists `DOTNET_ROOT=$HOME/.dotnet` because native DAB tool
hosts require it to locate the user-installed .NET runtime.

When `code` is available in the WSL shell, install the matching VS Code
extensions as part of setup with:

```bash
INSTALL_VSCODE_EXTENSIONS=1 bash .devcontainer/devcontainer-workflow.sh setup-wsl
```

Afterward, open a new terminal, activate the Python environment, and verify:

```bash
source .venv-linux/bin/activate
python3.14 --version
python -m pytest --version
dotnet --list-sdks
dab --version
openspec --version
docker version
```

### Python interpreter note

This workspace uses different Python environments depending on how it starts, but **both use Python 3.14.x** for consistency:

- **Dev container startup**: Uses `.venv-linux/bin/python` (Python 3.14, installed via devcontainer feature)
- **Native Ubuntu/WSL startup**: Uses `.venv-linux/bin/python` (Python 3.14, installed through the setup workflow)
- **Direct Windows startup**: Uses `.venv/Scripts/python.exe` (Python 3.14, managed by Windows)

That split keeps the right interpreter selected without needing to change settings manually when switching between Linux and Windows, while maintaining version parity across both paths.

### Aspire dashboard

When you run an Aspire application, the dashboard starts on port **18888**. VS Code automatically forwards this port and opens it in your browser. If it does not open automatically, navigate to `http://localhost:18888`.

### Optional local-only host mount via `.env.local`

Use this pattern if you want to mount an extra local host folder (for caches, datasets, or tooling) without breaking Codespaces.

1. Copy `.devcontainer/.env.local.example` to `.devcontainer/.env.local`.
2. Set `DEVCONTAINER_HOST_DATA_PATH` to a real host path on your machine.
3. Run:

   ```powershell
   .\.devcontainer\load-localenv.ps1
   ```

4. Restart VS Code Insiders so it picks up updated user environment variables.
5. Reopen the repository using **Dev Containers: Open Folder in Container...** and choose `.devcontainer/devcontainer.local.json`.

Notes:

- Default config `.devcontainer/devcontainer.json` remains portable for local + Codespaces.
- Local override `.devcontainer/devcontainer.local.json` adds a mount at `/workspace-data` using `${localEnv:DEVCONTAINER_HOST_DATA_PATH}`.
- If the environment variable is missing, local override startup will fail (expected behavior for explicit mount configs).

---

## Quick start: GitHub Codespaces

1. On the repository page, click **Code → Codespaces → Create codespace on main**.
2. Codespaces reads `.devcontainer/devcontainer.json` and builds the environment automatically.
3. The post-create script runs after the container is ready.
4. Open a terminal and run the same verification commands above.

> **Port forwarding in Codespaces:** The Aspire dashboard (18888) is forwarded automatically. Access it from the **Ports** tab in the VS Code web interface or the notification that appears in the terminal.
>
> **Mount behavior in Codespaces:** use the default `.devcontainer/devcontainer.json`. Do not use `.devcontainer/devcontainer.local.json` because it expects a local host path variable.

---

## Running the workshop on Azure

For an interactive cloud workstation, recreate the environment on an Ubuntu
Azure VM rather than exporting the complete WSL filesystem:

1. Provision an Ubuntu VM with enough disk for the repository, SDKs, and any
   Docker images or build outputs you expect to use.
2. Connect to the VM with SSH and configure GitHub authentication.
3. WSL does not need to be installed on the Azure VM. The VM is already a
   native Linux environment.
4. Clone this repository and install the same user-level toolchain:

   ```bash
   git clone https://github.com/ralphke/Agentic-Coding.git
   cd Agentic-Coding
   bash .devcontainer/devcontainer-workflow.sh setup-wsl
   ```

5. Authenticate the required CLIs and reopen the shell:

   ```bash
   gh auth login
   az login
   copilot login
   source .venv-linux/bin/activate
   ```

The workflow option retains the name `setup-wsl` for consistency with its
original use case, but the installer supports Ubuntu Linux generally, including
Ubuntu on WSL and an Azure VM.

If a full WSL backup is needed, `wsl --export` can archive the distribution from
Windows, but that archive is intended for restoration into WSL with
`wsl --import`; it is not a bootable Azure VM disk. For Azure migration, prefer
Git for source, a secret manager for credentials, and a freshly provisioned
Ubuntu VM or Dev Box.

Use an Azure Dev Box instead when the developer needs a managed Windows
workstation with a local WSL distribution. Use an Azure Ubuntu VM when a
headless or VS Code Remote-SSH Linux workstation is sufficient.

---

## What's in the devcontainer

| Component | How it's installed | Version |
|-----------|-------------------|---------|
| Python 3.14 | devcontainer feature `ghcr.io/devcontainers/features/python:1` with `version: "3.14"` | 3.14 (latest) |
| .NET 10 SDK | devcontainer feature `ghcr.io/devcontainers/features/dotnet:2` | 10.0 (latest) |
| Docker CLI (host socket) | devcontainer feature `ghcr.io/devcontainers/features/docker-outside-of-docker:1` | latest |
| Azure CLI | devcontainer feature `ghcr.io/devcontainers/features/azure-cli:1` | latest |
| .NET Aspire workload | `post-create.sh` → `dotnet workload install aspire` | latest |
| Data API Builder | `post-create.sh` → `dotnet tool install -g microsoft.dataapibuilder` | latest |
| VS Code extensions | C# Dev Kit, Python, Pylance, REST Client, Docker, GitHub Copilot | latest |

### Why docker-outside-of-docker?

.NET Aspire orchestrates service sidecars (database, cache, message broker) as Docker containers. It needs access to a compatible **host** Docker daemon to create and manage those containers. The Docker and Codespaces configurations use `docker-outside-of-docker` to mount the host socket; the WSL container configuration omits it.

---

## Port reference

| Port | Service | Notes |
|------|---------|-------|
| 18888 | Aspire Dashboard | Auto-opened in browser |
| 5000 | ASP.NET HTTP | Default Kestrel port |
| 5001 | ASP.NET HTTPS | Default Kestrel TLS port |
| 8000 | Python dev server | `python3 -m http.server 8000` |
| 1433 | SQL Server / DAB target | Used when running a local SQL container for DAB exercises |

---

## Reference

- [Dev Containers documentation](https://containers.dev)
- [VS Code Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
- [.NET 10 downloads](https://dotnet.microsoft.com/download/dotnet/10.0)
- [.NET Aspire overview](https://learn.microsoft.com/dotnet/aspire/get-started/aspire-overview)
- [Data API Builder docs](https://learn.microsoft.com/azure/data-api-builder/overview)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
