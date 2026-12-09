# Proposal

## Why

The workshop still teaches generic prompt wrappers, manually assembled specifications, and a simplified issue-to-Copilot lifecycle even though the repository now provides an OpenSpec CLI-first Software Fabric workflow with persona handoffs, quality gates, shared asset management, and archive readiness. Updating the labs now will keep the learning path aligned with the capabilities participants are expected to explore and prevent stale links or legacy commands from becoming the curriculum's source of truth.

## What Changes

- Modernize the beginner, intermediate, and advanced labs so the examples progress from prompt quality to an OpenSpec CLI-first, stage-gated Software Fabric lifecycle.
- Give learners a persistent visual progress artifact: a self-contained `workshop-progress.html` page started in the beginner lab and updated at each later milestone so the learner can see the current workflow state.
- Teach learners to build an evidence ledger showing which personas and workflows were actually observed during their sessions, using OpenSpec state, GitHub labels/comments, Actions runs, reviews, checks, and commits rather than inferring activity from configured files.
- Replace participant-facing `/opsx:*` instructions and manual change-folder construction with direct commands such as `openspec new change`, `openspec status`, `openspec instructions`, and `openspec validate`.
- Use the email-validation exercise as the intermediate end-to-end example, moving from a vague prompt baseline through proposal, scenarios, design, tasks, apply instructions, tests, and verification.
- Expand the advanced track to demonstrate idea intake, ordered persona handoffs, stage labels, test and security gates, conditional legal review, code review, deployment readiness, operations evidence, and archive readiness without claiming unsupported automation.
- Demonstrate the complete idea-tag-to-proposal-to-implementation transition through the SDLC Fabric, including proposal acceptance as the planning gate before implementation begins.
- Teach the distinction between consumer-project OpenSpec work in `openspec/` and reusable shared assets governed by `.agentic-shared.yml`.
- Correct stale lab paths and strengthen CI checks so renamed labs, required references, legacy slash commands, and invalid OpenSpec command examples are detected.

## Capabilities

### New Capabilities

- `workshop-curriculum`: A coherent beginner-to-advanced curriculum that teaches the repository's current OpenSpec CLI-first Software Fabric capabilities through runnable labs, accurate navigation, and automated consistency checks.

### Modified Capabilities

None.

## Impact

Affected areas are `lab/01-beginner/`, `lab/02-intermediate/`, `lab/03-advanced/`, `doc/workshop-roadmap.md`, related repository navigation references, and `.github/workflows/ci.yml`. The beginner lab will direct learners to create `src/workshop-progress.html` and later labs will update that learner-owned file. The change may update lab exercises and test fixtures that support the email example, but it does not modify the Software Fabric production workflow, managed shared assets, or the canonical agent and skill definitions.

## Scope

- Preserve the existing beginner, intermediate, and advanced learning sequence while making each stage build on the previous one.
- Keep OpenSpec CLI commands as the authoritative participant interface.
- Teach participants how to inspect CLI-provided instructions rather than manually reconstruct OpenSpec artifacts.
- Update navigation paths to match the repository's actual `01-beginner`, `02-intermediate`, and `03-advanced` directories.
- Add documentation validation to the existing CI workflow.
- Keep the learner progress page framework-free, responsive, keyboard usable, and understandable without relying on color alone.

## Out of Scope

- Replacing or synchronizing managed assets owned by `ralphke/agentic-shared`.
- Changing persona behavior, Software Fabric workflow YAML, or OpenSpec workflow instructions.
- Introducing a deployed sample application, backend service, frontend framework, or cloud credentials for the core labs.
- Requiring participants to invoke legacy `/opsx:*` command wrappers.
- Migrating or rewriting the repository's historical prompt archive.

## Scenarios

### Scenario: Intermediate learner completes a CLI-first OpenSpec change

- GIVEN a learner has completed the test-first intermediate lab
- WHEN the learner follows the spec-driven development lab
- THEN the learner creates a change with `openspec new change`
- AND uses `openspec status` and `openspec instructions` to discover the next artifact
- AND validates the completed change with the OpenSpec CLI
- AND does not need any `/opsx:*` command.

### Scenario: Advanced learner traces a Software Fabric handoff

- GIVEN a learner has completed the planning and implementation labs
- WHEN the learner labels a GitHub idea issue and runs the advanced lifecycle exercise
- THEN the learner can trace the issue from `idea` intake to `stage:proposal`
- AND can inspect, review, and accept the proposal and downstream planning artifacts
- AND can map an idea to proposal, design, implementation, test, security, review, deploy, operate, and archive evidence
- AND can explain which stage labels and quality gates block or permit the next handoff.

### Scenario: Learner uses a stale command or path

- GIVEN a stale lab command or obsolete lab directory reference is introduced
- WHEN the repository CI workflow validates workshop documentation
- THEN CI fails with a message identifying the obsolete reference
- AND the learner-facing documentation cannot silently drift from the repository's current layout and CLI.

### Scenario: Learner sees progress visually

- GIVEN a learner completes a workshop milestone
- WHEN the learner opens the workshop progress page
- THEN the completed milestone is visibly marked as complete
- AND the current or next milestone is distinguishable without relying on color alone
- AND the page remains usable on narrow and wide screens with keyboard navigation.

### Scenario: Learner identifies observed agent and workflow activity

- GIVEN a learner has completed or attempted a Software Fabric handoff
- WHEN the learner inspects the progress page's evidence ledger
- THEN each observed agent or workflow entry cites concrete evidence such as a stage label, handoff comment, Actions run, PR review, OpenSpec artifact state, check result, or commit
- AND configured but unobserved agents and workflows are not presented as having run
- AND unavailable or ambiguous evidence is shown as pending or not verifiable.

## Acceptance Criteria

- [x] Every participant-facing lab uses direct OpenSpec CLI commands for OpenSpec operations and contains no `/opsx:*` instructions.
- [x] The intermediate spec-driven lab creates and validates a real OpenSpec change instead of asking learners to hand-assemble one combined template.
- [x] The advanced labs cover all implemented Software Fabric stage categories and explain the evidence required at each gate.
- [x] The advanced lifecycle lab explicitly demonstrates `idea` intake, proposal creation and acceptance, and the approved handoff into implementation through the SDLC Fabric.
- [x] All workshop links and prerequisites use the actual `01-beginner`, `02-intermediate`, and `03-advanced` paths.
- [x] `.github/workflows/ci.yml` checks required lab files and rejects obsolete lab paths and legacy `/opsx:*` participant instructions, while `.agentic-shared.yml` protects that consumer-specific workflow from managed upstream synchronization.
- [x] The curriculum teaches local versus shared asset ownership without directing learners to edit managed shared files in place.
- [x] The beginner lab creates a self-contained progress page, and later labs update it to show prompt, test, OpenSpec, and Software Fabric progress.
- [x] The progress page includes an evidence ledger that lets learners distinguish configured agents/workflows from activity actually observed in their session.

## UX Applicability

```json
{
  "required": true,
  "reason": "The accepted scope adds a learner-created visual progress page with milestone, stage, and evidence-ledger views; UX content, accessibility, and responsive behavior require a brief."
}
```

## Build / Buy / Vibe

Build this locally using the repository's existing OpenSpec CLI, Markdown labs, Python exercises, and GitHub Actions. Reuse the current Software Fabric documentation and workflows as the source of truth; do not introduce an additional workshop framework or dependency.

## Legal / IP Notes

The work will revise repository-owned workshop documentation and reference existing first-party or credited external resources. It must not copy proprietary course material, credentials, or third-party content without attribution. No user data, regulated data, or new third-party licensing dependency is introduced.
