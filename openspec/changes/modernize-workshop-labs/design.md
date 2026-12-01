# Design

## Context

The workshop currently has five runnable labs under numbered level directories, but several parts still reflect the repository's earlier curriculum. The intermediate spec exercise manually builds a combined specification, the advanced lifecycle simplifies the implemented persona pipeline, and roadmap/navigation references still include obsolete paths. The repository's current source of truth is the OpenSpec CLI plus the Software Fabric personas, stage labels, workflow gates, and managed shared-asset manifest.

## Goals / Non-Goals

**Goals:**

- Reorganize the existing labs around a progressive capability map rather than isolated prompts.
- Make direct OpenSpec CLI commands the participant-facing contract for planning, apply, validation, and archive inspection.
- Preserve the email-validation exercise because it is small enough for learners while exercising artifacts, scenarios, implementation tasks, tests, and iteration.
- Demonstrate the real `idea` label to proposal to accepted implementation transition and subsequent stage-gated handoffs.
- Give learners a persistent visual progress page that evolves with the curriculum.
- Validate participant-facing curriculum drift in the existing CI workflow without adding a production dependency.

**Non-Goals:**

- Editing or synchronizing managed shared assets.
- Changing Software Fabric agent behavior or workflow automation.
- Requiring a live cloud deployment, observability backend, or production target.
- Adding a frontend framework, backend, or authenticated progress service.
- Teaching `/opsx:*` wrappers as the supported learner interface.
- Replacing historical prompt files in `.github/prompts/`.

## Decisions

### 1. Use capability progression as the curriculum spine

The roadmap and labs will explicitly map to this sequence:

```text
Prompt clarity
  -> test-first feedback
  -> OpenSpec CLI artifacts
  -> apply and verification
  -> idea intake and persona handoffs
  -> security/legal/review gates
  -> deployment and operations evidence
```

Rationale: this preserves the workshop's current levels while exposing the capabilities now present in the repository.

Alternative considered: replace all labs with one full lifecycle exercise. Rejected because a single long exercise would make beginner onboarding and focused intermediate practice harder to facilitate.

### 2. Make the email-validation example the OpenSpec thread

The spec-driven lab will retain the baseline prompt but then use one named change:

```powershell
openspec new change email-validation
openspec status --change email-validation --json
openspec instructions <artifact> --change email-validation --json
openspec instructions apply --change email-validation --json
openspec validate email-validation --type change --strict
```

Learners will inspect the generated instructions and write the requested artifacts rather than copying a legacy combined template. The exact exercise must account for an existing change by instructing the learner to choose a distinct suffix if `email-validation` already exists.

Rationale: the feature is intentionally small, has observable edge cases, and already has suitable Python exercise files.

Alternative considered: introduce a new application feature. Rejected because setup cost would obscure the workflow lesson.

### 3. Treat acceptance as a visible gate between planning and apply

The intermediate lab will end with a proposal review checkpoint, then show how the accepted plan unlocks implementation. The advanced lab will repeat the same gate at an issue-driven level:

```text
idea issue
  -> Product Owner proposal
  -> human acceptance
  -> delta spec + design + tasks
  -> stage:implement
  -> implementation PR
```

Rationale: this matches the repository's mandatory planning contract and prevents learners from treating file existence or CLI readiness as acceptance.

Alternative considered: allow the agent to move directly from proposal creation to implementation. Rejected because it would teach the exact planning bypass the repository prohibits.

### 4. Teach the real SDLC Fabric while degrading safely

The advanced lifecycle lab will use the current personas, stage labels, workflows, and expected evidence. GitHub-dependent actions are framed as observable demonstrations when repository permissions allow them. Participants without coding-agent or deployment access will inspect the same stage contracts, workflow definitions, checks, and artifact handoffs without fabricating a successful deployment.

Rationale: the repository currently orchestrates stage comments and labels, but not every live deployment or persona action is guaranteed in every fork.

Alternative considered: simulate every stage with no GitHub references. Rejected because the repository's issue and PR integration is a central capability learners should inspect.

### 5. Keep shared-asset management separate from the core curriculum

The labs will teach that `openspec/` belongs to the consumer project and that `.agentic-shared.yml` identifies managed upstream assets. The optional maintainer section may use read-only commands such as `openspec store list --json` and `openspec context --json --store agentic-shared`, but the core learner path will not edit or synchronize managed files.

Rationale: this protects ownership boundaries and avoids requiring a machine-local store registration for ordinary workshop completion.

Alternative considered: make shared-store setup a beginner prerequisite. Rejected because it is contributor-specific and unrelated to learning the product workflow.

Consumer-specific workflow policy is explicit: `.github/workflows/ci.yml` is
listed in `protected_paths` because its curriculum checks depend on files that
exist only in this workshop repository. Other managed workflows continue to
sync from `agentic-shared`.

### 6. Add lightweight curriculum drift checks to CI

The existing consumer-local `workshop-structure-check` job will:

- enumerate all five required lab files once
- reject obsolete `lab/beginner/`, `lab/intermediate/`, and `lab/advanced/` references in participant-facing workshop files
- reject `/opsx:*` commands in `lab/`
- assert that the spec-driven lab contains the core CLI commands used in the exercise

Rationale: shell checks are sufficient for documentation drift and do not add dependencies or require OpenSpec initialization in GitHub Actions.

Alternative considered: execute OpenSpec examples in CI. Rejected because examples create learner-specific changes and would add state-management complexity better left to explicit validation commands in the lab.

The workflow remains free of long curriculum guidance: the labs and roadmap
explain the learning flow, while CI enforces only stable invariants and emits
short actionable diagnostics.

### 7. Build one learner-owned static progress page across the labs

The beginner lab will direct the learner to create `src/workshop-progress.html` as a self-contained HTML, CSS, and small inline JavaScript page. Later labs update only the page's milestone data or status presentation:

```text
Beginner:
  Prompting -> Complete

Intermediate:
  Testing -> Complete
  OpenSpec Planning -> Complete
  Verification -> Complete

Advanced:
  Idea -> Proposal -> Design -> Implement -> Test
       -> Security -> Review -> Deploy -> Operate -> Archive
```

The experience follows UX-01 through UX-07 from `ux-brief.md`: visible summary, non-color statuses, keyboard access, responsive reflow, visible Software Fabric state, and evidence-backed activity observation. It remains manually updated by the learner, so the repository does not need a backend or authenticated GitHub/OpenSpec integration.

Rationale: a persistent visual artifact lets learners see the abstract workflow become concrete while staying within the beginner setup.

Alternative considered: add a framework-based dashboard with live API integration. Rejected because dependency installation, authentication, CORS, and state handling would overshadow the workshop goals.

### 8. Use an evidence ledger for agent and workflow activity

The advanced lab will teach learners to collect observable evidence and add only
verified records to the progress page:

| Evidence source | What it proves | What it does not prove |
| --- | --- | --- |
| `openspec status`, `openspec show`, and artifacts | Artifact and task state for a change | That a specific persona produced the artifact |
| Issue/PR labels | The current or prior stage transition recorded in GitHub | That every required task for the stage completed |
| Persona handoff comments | Which persona or next actor was named by the handoff | That the named persona is currently running |
| GitHub Actions run/check history | Which workflow or job executed and its result | That an uninstrumented local agent session ran |
| PR review state and comments | Review activity and disposition | A complete security or legal approval unless explicitly recorded |
| Git history and co-author trailers | Who or what Git attributed to a commit | All tools or reasoning used in the coding session |
| Agents application session/history | The local session and actions the application exposes | Repository workflows that never emitted GitHub evidence |

Each ledger entry will contain `Actor or workflow`, `Observation`,
`Evidence source`, and `State`. Allowed states are `Observed`, `Pending`, and
`Not verifiable`. A configured `.github/agents/` or `.github/workflows/` file is
configuration evidence only and is never recorded as an execution.

Rationale: this prevents the visual page from presenting configuration as
runtime activity and teaches participants to preserve auditable evidence.

Alternative considered: instrument every agent and workflow centrally. Rejected
because the workshop does not own a cross-runtime tracing system and local
session data may be private or unavailable.

## Risks / Trade-offs

- [CLI syntax changes over time] -> Teach learners to inspect `openspec --help` and `openspec instructions`; CI validates the expected command family used by this workshop rather than parsing every CLI option.
- [GitHub automation differs across forks] -> Separate required local learning outcomes from permission-dependent observations and include a read-only evidence path.
- [Labs and production workflows evolve at different rates] -> Keep the implemented workflows and personas as the cited source of truth and add drift checks for commands, paths, and required lab coverage.
- [The advanced lab becomes too long] -> Split learning into observation, accepted implementation, and verification checkpoints; keep cloud deployment as an evidence review or optional facilitator step.
- [A learner's change name collides with an existing change] -> Instruct learners to append a unique suffix while keeping the rest of the workflow unchanged.
- [Historical prompt files contain legacy references] -> Limit checks to participant-facing labs and navigation documents; preserve historical prompt files as records.
- [Learners mistake a manual status for verified evidence] -> Require every visual completion state to reference the command, test, artifact, or check that justified it and label unverified stages as pending or blocked.
- [Learners claim an agent ran because its file exists] -> Use the evidence ledger and distinguish repository configuration from execution evidence; keep unsupported entries in Pending or Not verifiable.
- [The progress page becomes visually inaccessible] -> Preserve text/semantic status, keyboard focus, contrast, reduced-motion compatibility, and reflow as explicit UX-01 through UX-07 QA checks.

## Migration Plan

1. Update the learner-facing roadmap and lab links to match the numbered directories.
2. Rewrite the spec-driven intermediate lab around CLI discovery, artifact instructions, planning acceptance, apply, and validation.
3. Refresh the test/refactor and advanced labs to feed and consume the same change workflow.
4. Add a Software Fabric evidence table and shared/local ownership guidance to the advanced track.
5. Add documentation drift checks to the existing CI job.
6. Run targeted Markdown, path, legacy-command, and OpenSpec validation; address findings before presenting the implementation.
7. Validate the learner progress page instructions against UX-01 through UX-07 and the relevant static-file checks.

Rollback consists of reverting only the workshop documentation and CI changes from this change. No data migration or runtime deployment rollback is required.
