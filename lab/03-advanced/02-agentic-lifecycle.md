# Lab 02: Full Software Fabric Lifecycle (Advanced)

## Goal

Trace a change from an `idea` issue through proposal creation, acceptance,
implementation, quality gates, deployment evidence, operations, and archive
readiness. The learner will identify each persona and workflow from observable
evidence and update the visual progress page throughout the lifecycle.

## Prerequisites

- Completed `lab/03-advanced/01-agentic-cicd.md` **or** passed the experienced
  participant checkpoint below
- A fork where Actions and issues can be exercised, or read-only access to an
  existing Software Fabric issue/PR for observation
- The accepted OpenSpec and progress-page practices from the intermediate labs
- Maintainer permissions for live label changes, if performing the full run

## Experienced participant checkpoint

Skip Advanced 01 only when you can demonstrate all of the following:

- Locate an issue or PR label and explain the evidence it does and does not
  provide.
- Identify a GitHub Actions workflow run, job, and check result independently.
- Distinguish configured agent/workflow files from evidence that they executed.
- Verify Copilot assignment, kickoff comments, PR creation, reviews, and commits
  as separate observations.
- Record `Observed`, `Pending`, and `Not verifiable` entries with cited sources
  on `src/workshop-progress.html`.

If any item is uncertain, complete Advanced 01 before continuing.

## The lifecycle

```text
idea
  -> Product Owner: proposal and acceptance
  -> UX Designer: visual brief, when required
  -> Architect: delta specs, design, tasks
  -> Developer: implementation
  -> QA: tests and coverage
  -> Security: automated and manual review
  -> Legal: conditional risk review
  -> Code Review: approval
  -> DevOps/SRE: deployment readiness and evidence
  -> Operations/SRE: SLOs, runbooks, stability, archive
```

The stage label records current workflow state. It does not prove that every
required task in that stage was completed.

## Phase 1 - Capture an idea

Create an issue with `.github/ISSUE_TEMPLATE/idea-capture.yml`:

> Add a workshop command summary page for the current OpenSpec change.

Apply the `idea` label if the template did not already add it.

Observe the `SDLC Orchestrator` response. For an `idea` issue, the configured
workflow acknowledges intake and adds `stage:proposal`.

Before repository capture, the requester must choose:

- **Proceed**
- **Defer**
- **Do not pursue**

The issue label alone is not implementation authorization.

Record the idea label, Proceed decision, and orchestrator comment as separate
evidence rows on `src/workshop-progress.html`.

## Phase 2 - Proposal and explicit acceptance

The Product Owner stage uses direct OpenSpec CLI commands in the local
repository:

```powershell
openspec context --json
openspec list --json
openspec new change "<change>"
openspec status --change "<change>" --json
openspec instructions proposal --change "<change>" --json
```

Inspect the resulting proposal for:

- Scope and out-of-scope items
- At least three testable scenarios
- Binary acceptance criteria
- UX applicability
- Build/Buy/Vibe and applicable legal/IP notes

The requester or maintainer must explicitly accept the current proposal. Record
the acceptance comment or reaction. If no current acceptance evidence exists,
keep implementation `Blocked`.

## Phase 3 - Conditional UX and accepted design

If UX applicability is `true`, the visual change must advance through
`stage:ux` and produce `ux-brief.md` with stable acceptance criteria.

If UX applicability is `false`, no UX brief or UX-specific validation is
required; advance to design after functional proposal acceptance.

Then complete the planning set through the CLI:

```powershell
openspec instructions specs --change "<change>" --json
openspec instructions design --change "<change>" --json
openspec instructions tasks --change "<change>" --json
openspec status --change "<change>" --json
openspec validate "<change>" --type change --strict
```

Review the full current plan and accept it before implementation. This handoff
is represented by `stage:design` and then `stage:implement`.

## Phase 4 - Implementation and evidence

Inspect the authoritative apply state:

```powershell
openspec instructions apply --change "<change>" --json
```

Implement the pending tasks in order and check off a task only after its
specified behavior and verification are complete.

The implementation PR should cite the change folder and scenarios. Add these
observable sources to the progress page:

- The `stage:implement` label
- Relevant task checkboxes
- The implementation commit or PR
- The test command result

Do not infer a Developer Agent session from a commit alone; commit attribution
does not identify every tool or agent involved.

## Phase 5 - Stage-gate evidence

Use this table to decide whether a handoff is permitted:

| Stage | Representative evidence | Blocks the next stage when |
| --- | --- | --- |
| Proposal | `stage:proposal`, proposal artifact, explicit acceptance | Acceptance is missing, stale, or scope is unclear |
| UX | `stage:ux`, applicable `ux-brief.md`, resolved blocking questions | Visual applicability requires UX and the brief is incomplete |
| Design | `stage:design`, delta specs, design, tasks, strict validation | Required planning artifacts or acceptance are missing |
| Implement | `stage:implement`, implementation diff, completed task evidence | Tasks or accepted behavior are incomplete |
| Test | `stage:test`, scenario tests, successful run, at least 80% new-code coverage | Tests are missing, failing, or applicable UX criteria lack evidence |
| Security | `stage:security`, green Security checks, review report | CRITICAL/HIGH findings remain or required automation is absent/failing |
| Legal | `stage:legal`, legal risk assessment, `legal:approved` | `legal:blocked` or required `legal:approved` is absent |
| Review | `stage:review`, PR review approval | Blocking comments remain or legal prerequisites are unresolved |
| Deploy | `stage:deploy`, deployment and smoke/integration evidence | Required approval or checks fail; do not infer a deployment from a comment |
| Operate | `stage:operate`, SLOs, alerts, runbooks, stability evidence | Monitoring, stability, or required incident follow-up is incomplete |
| Archive | completed tasks, quality gates, verified deltas, archive result | Any mandatory gate, delta sync, or external check is unmet |

The legal stage is conditional. If the proposal or implementation triggers the
repository's legal-risk criteria, retain `stage:legal` until an approved
disposition exists.

## Phase 6 - Identify agents and workflows from evidence

Use the progress page evidence ledger:

| Actor or workflow | Evidence to inspect | Safe state |
| --- | --- | --- |
| Product Owner Agent | Proposal artifact plus explicit acceptance and handoff label/comment | `Observed` only if the sources exist |
| UX Designer Agent | `stage:ux`, `ux-brief.md`, design handoff comment | `Observed`, `Pending`, or `Not verifiable` |
| Architect Agent | `stage:design`, design/spec/tasks artifacts, implementation handoff | `Observed` only from linked artifacts or handoff |
| Developer Agent | Implementation task evidence, diff, commits, PR | `Observed` for the work, not every tool used |
| QA Engineer Agent | Tests, coverage/check result, `stage:security` handoff | `Observed` only with result evidence |
| Security workflow / Security Agent | `Security` Actions run, scan result, security report | Split automated workflow and manual review evidence |
| Legal & Compliance Agent | Legal risk assessment and disposition label | `Pending` if required but absent |
| Code Reviewer Agent | PR review, comments, approval | `Observed` only when review evidence exists |
| DevOps/SRE | Deployment workflow/run, smoke or integration evidence | Never claim from label alone |
| Operations SRE | SLO/runbook/stability/archive evidence | `Pending` until evidence exists |

Use `Not verifiable` when local session data or external deployment access is
unavailable. A file under `.github/agents/` or `.github/workflows/` proves
configuration, not execution.

## Phase 7 - Inspect GitHub events

Use:

```powershell
gh issue view <issue-number> --json number,title,labels,comments
gh pr view <pr-number> --json number,title,labels,reviews,comments,statusCheckRollup,commits
gh pr checks <pr-number> --required
gh run list --limit 20
```

For local changes:

```powershell
openspec status --change "<change>" --json
openspec show "<change>" --type change
git --no-pager log --oneline -10
```

Match the evidence to the responsible persona and next permitted handoff.

## Phase 8 - Deployment, operations, and archive

This workshop repository may not include an active production target. A learner
with deployment permissions may:

1. Observe the `stage:deploy` gate and deployment workflow.
2. Capture smoke and integration results.
3. Confirm the `stage:operate` handoff.
4. Record SLO, alert, runbook, stability, and incident evidence.

A learner without deployment access inspects the configured gate and agent
contracts, marks deployment and operations `Not verifiable`, and stops short of
claiming production success.

Archive only after all mandatory evidence is complete and deltas are valid:

```powershell
openspec archive "<change>"
```

For a workshop-only exercise, it is valid to stop at archive readiness if
external quality gates or deployment evidence cannot be verified. Do not use a
confirmation prompt to bypass those gates.

## Local project and shared asset ownership

Your workshop change belongs to this repository's local `openspec/` root. Run
OpenSpec commands without a store selector for that work.

`.agentic-shared.yml` identifies reusable agents, skills, prompts, instructions,
and workflows owned by `ralphke/agentic-shared`. Maintainers may inspect that
registered store when they have it available:

```powershell
openspec store list --json
openspec context --json --store agentic-shared
openspec list --json --store agentic-shared
```

Do not select the shared store for the learner change, and do not edit managed
shared assets in place. Propose shared changes upstream, then use the reviewed
synchronization workflow to consume a tagged update.

## Phase 9 - Update the progress page

For every stage:

1. Set the stage status from the verified gate state.
2. Add or update an evidence-ledger row.
3. Include the exact source, such as an issue number, PR number, Actions run,
   check name, artifact path, or commit.
4. Leave unobserved stages `Pending` or `Not verifiable`.
5. Verify that text, keyboard access, narrow-screen reflow, and the stage order
   remain understandable after the update.

## Permission-limited alternative

If GitHub or deployment operations are unavailable:

- Read the idea issue template and orchestrator jobs.
- Walk through each stage table using a sample issue/PR or the existing files.
- Identify the exact evidence that would prove a handoff.
- Mark all unexecuted stages `Not verifiable`.
- Do not fabricate labels, reviews, checks, deployments, SLOs, or archive
  outcomes.

## Success criteria

- The learner traces an `idea` label through proposal, acceptance, and approved
  implementation.
- UX is required only when the accepted applicability decision says the change
  affects a visual interface.
- Every stage has an evidence source or an explicit unverified state.
- Configured personas and workflows are distinguished from observed activity.
- No implementation, review, deployment, or archive gate is claimed from a
  label alone.
- The progress page shows the current stage, next handoff, blockers, and evidence
  ledger without relying on color alone.
- The learner can explain which OpenSpec CLI state is authoritative for the
  change artifacts.

## Suggested references

- `.github/ISSUE_TEMPLATE/idea-capture.yml`
- `.github/agents/`
- `.github/workflows/sdlc-orchestrator.yml`
- `.github/instructions/openspec-workflow.instructions.md`
- `.agentic-shared.yml`
- [OpenSpec](https://github.com/Fission-AI/OpenSpec)
