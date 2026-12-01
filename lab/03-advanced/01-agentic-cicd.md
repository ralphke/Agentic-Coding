# Lab 01: Evidence-Based Agentic CI/CD (Advanced)

> **Optional bridge for experienced participants:** Complete this lab on the
> standard path. If you already understand issue routing, GitHub Actions runs,
> pull-request checks, review evidence, and configuration-versus-execution
> reasoning, continue directly to
> `lab/03-advanced/02-agentic-lifecycle.md` after passing its evidence-readiness
> checkpoint.

## Goal

Trace an issue-to-pull-request run using observable GitHub evidence, rather than
assuming that a configured agent or workflow executed. You will link the run to
an accepted OpenSpec change, update the progress page, and identify exactly
which parts succeeded, failed, or remain unverified.

## Prerequisites

- Completed `lab/02-intermediate/02-spec-driven-development.md`
- An accepted OpenSpec change whose tasks are ready for implementation
- GitHub Actions enabled in the learner fork
- Copilot coding agent enabled for the live routing exercise, or permission to
  observe an existing routed issue
- GitHub CLI authenticated for optional command-line inspection

## Phase 1 - Confirm the implementation contract

Run locally:

```powershell
openspec status --change "<change>" --json
openspec instructions apply --change "<change>" --json
openspec validate "<change>" --type change --strict
```

Before creating the issue, confirm:

- Proposal and spec acceptance is current.
- Delta specs, design, and tasks exist.
- The implementation tasks are concrete and testable.
- The issue will reference the change and its acceptance criteria.

Do not use the Copilot Task template to bypass the planning gate.

## Phase 2 - Create the routed task

Create an issue from `.github/ISSUE_TEMPLATE/copilot-task.yml`. Include:

- The OpenSpec change name
- The behavior to implement
- Binary acceptance criteria copied or linked from the accepted artifacts
- The test plan
- Constraints and non-goals

Apply the `copilot-task` label. The router at
`.github/workflows/copilot-task-router.yml` is configured to:

- Add routing labels
- Attempt to assign `copilot`
- Post an `@copilot` kickoff comment

These are expected capabilities, not evidence that assignment succeeded.

If the learner lacks permission to assign Copilot, continue with the read-only
inspection exercise instead of manufacturing a successful routing event.

## Phase 3 - Inspect routing evidence

Use the GitHub web UI or GitHub CLI:

```powershell
gh issue view <issue-number> --json number,title,labels,assignees,comments
gh run list --workflow copilot-task-router.yml --limit 5
gh run view <run-id> --log
```

For each observation, record:

1. What happened
2. What source proves it
3. Whether the source shows success, failure, or an unavailable outcome

Examples:

| Observation | Evidence |
| --- | --- |
| Router workflow executed | A completed Actions run for `copilot-task-router.yml` |
| Copilot assignment succeeded | The issue's assignee list contains `copilot` |
| Kickoff was posted | The issue comments contain the generated `@copilot` comment |
| A PR was created | A pull request links to the issue or references its branch |

Do not record "Copilot ran" from the existence of
`.github/workflows/copilot-task-router.yml`.

## Phase 4 - Inspect the pull request

When a PR is available, run:

```powershell
gh pr view <pr-number> --json number,title,labels,reviews,comments,statusCheckRollup,commits
gh pr checks <pr-number>
```

Separate the evidence sources:

- OpenSpec artifacts: prove change intent and task state
- PR labels: prove recorded stage state
- Check runs: prove which automated jobs ran and their results
- Reviews: prove the recorded review disposition and comments
- Commits: prove authorship metadata and changed history
- The Agents application session/history: may show local agent activity exposed
  by the application, but does not prove an unrelated GitHub workflow ran

Review the PR against the accepted scenarios. If a behavior or scope change is
needed, update the planning artifacts and renew acceptance before continuing.

## Phase 5 - Exercise CI and review

Observe the checks configured in this repository:

- Workshop structure and Markdown checks
- Scenario-aligned test execution
- Security and supply-chain workflows
- Stage-specific orchestration jobs
- Review approval requirements

If a check fails, use its run or check evidence to identify the failing job and
task. Do not mark the stage `Complete` until a successful rerun exists.

If the runner or permissions are unavailable, set the evidence state to
`Not verifiable` or `Pending`. Do not replace the missing result with a
green-looking assumption.

## Phase 6 - Update the visual activity ledger

Extend `src/workshop-progress.html` with:

- A stage list showing Proposal, Design, Implement, Test, Review, and later
  Software Fabric stages
- Text-based state for `Complete`, `In progress`, `Pending`, `Blocked`, and
  `Not started`
- Evidence rows for every observed agent or workflow

Use this vocabulary:

| State | Meaning |
| --- | --- |
| `Observed` | A concrete session, GitHub, Actions, review, or repository source proves the entry occurred |
| `Pending` | The action is expected but its result has not been collected |
| `Not verifiable` | The available environment cannot expose enough evidence to determine the outcome |

An entry must cite a source. A configured agent file is configuration evidence,
not runtime evidence.

## Permission-limited alternative

If live assignment or Actions execution is unavailable:

1. Inspect `.github/workflows/copilot-task-router.yml`.
2. Inspect one existing issue or PR timeline if available.
3. Compare the configured behavior with the evidence that a run would need.
4. Add `Pending` or `Not verifiable` entries to the page with the missing source.
5. Complete the reasoning and review checklist without claiming a live run.

## Success criteria

- The routed issue links to an accepted OpenSpec change.
- Assignment, kickoff, PR creation, checks, and reviews are each verified
  independently or marked unverified.
- The learner can explain why a configured file is not evidence of execution.
- The progress page distinguishes stage state from evidence state.
- A required failure blocks progress until new evidence exists.
- No unsupported success claim is made for unavailable GitHub permissions.

## Reflection

- Which event most directly proved that the routing workflow executed?
- Which evidence could exist even if no implementation work occurred?
- What additional evidence would turn `Pending` into `Observed`?
