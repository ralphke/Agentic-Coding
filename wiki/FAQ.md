# Participant FAQ

## What is this repository?

**Agentic-Coding** is a hands-on GitHub Copilot workshop repository. It teaches prompt quality, agent-first development, spec-driven workflows, and autonomous SDLC patterns across beginner, intermediate, and advanced levels.

## Who is this workshop for?

This workshop is intended for developers at multiple experience levels:

- **Beginner** — prompt crafting, chat context, and safe code generation
- **Intermediate** — tests, refactoring, and spec-driven development
- **Advanced** — issue-driven automation, CI/CD, and full agentic lifecycle workflows

## What should I install before the workshop?

At minimum, install and prepare:

- **VS Code Insiders**
- The **VS Code Agents application**
- A **GitHub account with GitHub Copilot access**

For local container-based work on macOS or Windows 11, also install:

- **Docker Desktop**, or on Windows [WSL containers](../doc/environments.md#windows-alternative-wsl-containers-without-docker-desktop) for workflows that do not need a Docker socket.

See `doc/setup.md` and `doc/environments.md` for detailed setup steps.

## What is the primary IDE for the workshop?

The workshop is designed around the **VS Code Agents application**, bundled with **VS Code Insiders**. The labs assume an agent-first workflow where chat is the primary interface.

## Can I use GitHub Codespaces instead of a local setup?

Yes. The repository supports **GitHub Codespaces** and shares the same `.devcontainer/devcontainer.json` configuration used for local devcontainers.

## What tools and runtimes are included in the devcontainer?

The recommended environment includes:

- **Python 3.14**
- **.NET 10 SDK**
- **.NET Aspire**
- **Data API Builder (DAB)**
- **OpenSpec CLI** (with Node.js LTS)
- **Docker CLI**
- Supporting VS Code extensions such as Python, C# Dev Kit, Docker, and GitHub Copilot

## How do I verify my environment is working?

Run these commands in the devcontainer or Codespace terminal:

```bash
python3 --version
dotnet --version
dab --version
openspec --version
docker version
```

You should see installed versions for the core workshop tooling.

## Where should I start?

Start with these documents:

- `doc/setup.md`
- `doc/environments.md`
- `doc/workshop-roadmap.md`
- `lab/01-beginner/01-copilot-foundations.md`

## What are the workshop tracks?

### Beginner

- Prompt quality
- Chat context
- Safe code generation

### Intermediate

- Tests and refactoring
- Review loops
- Structured spec-driven development

### Advanced

- Issue-driven automation
- CI/CD with Copilot
- Agentic SDLC workflows

## Do I need to know Python or .NET in advance?

Not necessarily. The workshop uses both ecosystems to demonstrate realistic agent workflows, but the main learning goal is how to work effectively with GitHub Copilot and agentic delivery patterns.

## What does “agentic” mean in this workshop?

Here, **agentic** means working with Copilot as an implementation partner that can act on prompts, issues, specs, and workflow context — not just as an inline code completion tool.

## What is OpenSPEC and why does it matter to participants?

OpenSpec is the structured specification model used throughout the
intermediate and advanced workshop. It helps define work through proposals,
delta specs, designs, and task lists so humans and agents share durable
acceptance criteria.

The OpenSpec CLI is the learner-facing operational entry point. Use
`openspec context --json`, `openspec list --json`, `openspec status`,
`openspec instructions`, and `openspec validate` to discover and verify each
step. Agent skills can assist internally, but they do not replace CLI state or
the returned instructions.

## How is work organized in the repository?

The main structure is:

- `.github/prompts` — saved workshop prompts
- `.github/workflows` — automation and CI
- `doc` — setup and workshop guidance
- `lab` — participant exercises by level
- `openspec` — source-of-truth specs and in-flight changes
- `spec` — legacy reference templates, not the participant workflow
- `src` / `tests` — exercise code and validation assets

---

## Maintainer FAQ

## What is the purpose of the maintainer workflow in this repository?

Maintainers use this repository to run, evolve, and extend a GitHub Copilot workshop. That includes keeping labs coherent, preserving prompt history, maintaining automation, and aligning documentation with the spec-driven workflow model.

## What is the recommended process for adding new workshop content?

When adding content:

1. Define the learning objective
2. Decide which audience level it belongs to
3. Add or update the relevant lab or documentation
4. Include expected outcomes and validation criteria
5. Record the build/update prompt in `.github/prompts` in chronological order

## Where should new prompts be stored?

Workshop prompts belong in **`.github/prompts`**. Preserve the repository's established naming convention: numbered workshop-build prompts remain chronological, while shared command prompts use descriptive names such as `openspec-apply-change.prompt.md`.

## What is the OpenSPEC structure in this repo?

In-flight and spec-driven changes are organized under `openspec/`, including patterns such as:

- `openspec/config.yaml`
- `openspec/specs/<domain>/spec.md`
- `openspec/changes/<slug>/proposal.md`
- `openspec/changes/<slug>/design.md`
- `openspec/changes/<slug>/tasks.md`

## How should maintainers start a new change?

Common entry points include:

- creating an issue from the idea capture template
- running `openspec new change "<slug>"`
- using `openspec instructions proposal`, `specs`, `design`, and `tasks` to
  create the planning set
- using `openspec instructions apply` after explicit planning acceptance
- running `openspec validate` before a handoff
- using `openspec archive` only after all quality gates pass

## How is automation triggered?

The repository combines OpenSpec CLI workflows with GitHub automation. The Copilot Task template and **`copilot-task`** label route issue-driven work when that workflow is enabled; OpenSpec artifacts remain the source of truth for scope, scenarios, design, and tasks.

Shared agents, skills, prompts, instructions, and selected workflows are synchronized from tagged releases of `ralphke/agentic-shared`. The manifest pins `agentic-shared@v1.2.0` and names the registered OpenSpec store with `source.store_id`; the local store path is resolved by OpenSpec and is not stored in the repository. This consumer's OpenSpec commands use `openspec/` by default; pass `--store agentic-shared` only for shared-repository work.

## How should maintainers update shared agentic assets?

Use the OpenSpec store ID for shared-repository operations, and use the local sync script or GitHub workflow to distribute release assets:

```bash
openspec store list --json
openspec store doctor agentic-shared
openspec list --store agentic-shared --json
python <resolved-store>/.github/scripts/validate_agentic_shared_manifest.py .agentic-shared.yml
python .github/scripts/sync_agentic_shared.py --target-version v1.2.0
```

The local script resolves `agentic-shared` through `openspec context --json --store agentic-shared`, verifies its Git origin, and uses three-way conflict detection. For a reviewed GitHub update, dispatch `.github/workflows/agentic-shared-sync.yml`; it uses tagged remote checkouts and opens a pull request. Both paths must stop rather than overwrite managed files with unresolved local changes.

## What do the PR stage labels represent?

The labels indicate progress through the SDLC pipeline, including stages such as:

- `stage:proposal`
- `stage:design`
- `stage:implement`
- `stage:test`
- `stage:security`
- `stage:review`
- `stage:deploy`
- `stage:operate`
- `archived`

## What should CI validate in this repository?

Current validation themes include:

- workshop file structure
- presence of devcontainer assets
- valid `devcontainer.json`
- `post-create.sh` shell validity expectations
- ordered prompt naming in `.github/prompts`
- `.agentic-shared.yml` schema and pinned revision
- OpenSpec structure and dependency pinning via `bash scripts/validate-openspec-local.sh all`

## How should maintainers think about environment support?

The repo is designed to support:

- local devcontainers on macOS
- local devcontainers on Windows 11
- GitHub Codespaces

Maintainers should keep these paths aligned so workshop participants get a consistent environment regardless of device.

## Can this repository be reused for internal training or team enablement?

Yes. It can serve as a reusable foundation for:

- Copilot workshops
- internal developer enablement
- spec-driven engineering experiments
- autonomous SDLC demonstrations

If you adapt it, keep prompts, workflows, docs, and specs consistent so the automation model remains understandable.

## What documents should maintainers keep aligned?

At minimum, keep these aligned when the workshop evolves:

- `README.md`
- `doc/setup.md`
- `doc/environments.md`
- `doc/workshop-roadmap.md`
- `openspec/changes/README.md`
- `.agentic-shared.yml` and `.github/workflows/agentic-shared-sync.yml` when shared assets change

## When should content live in the wiki instead of the repository?

Use the wiki for reader-friendly, navigable reference material such as FAQs, onboarding notes, and workshop companion pages. Keep versioned operational assets — labs, specs, workflows, prompts, and environment configuration — in the repository itself.
