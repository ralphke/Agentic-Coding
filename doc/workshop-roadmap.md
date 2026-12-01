# Workshop Roadmap

## Prerequisites

Before attending the workshop, every participant completes `doc/setup.md`:

- Install VS Code Insiders and open the VS Code Agents application
- Sign in with an account that has GitHub Copilot access
- Clone and trust this repository
- Confirm a browser or HTML preview is available
- Verify `openspec --version` and the Python test environment

## Learning progression

Each lab builds on a visible learner-owned artifact:
`src/workshop-progress.html`. The page starts as a simple milestone dashboard and
eventually shows Software Fabric stages and an evidence ledger for observed
agents and workflows.

```text
Prompt quality
  -> visual validation
  -> test-first feedback
  -> OpenSpec CLI planning and apply
  -> evidence-based CI/CD
  -> idea-to-implementation Software Fabric handoffs
  -> security, review, deployment, operations, and archive evidence
```

## Audience levels

### Beginner

Outcome: provide clear context, validate an agent-generated visual result, and
record evidence instead of assuming that an agent or workflow ran.

Lab:

- `lab/01-beginner/01-copilot-foundations.md`

Visual result: `src/workshop-progress.html` with a progress summary, milestone
states, keyboard access, responsive reflow, and an evidence table.

### Intermediate

Outcome: protect behavior with tests, drive a real change through direct
OpenSpec CLI instructions, and separate planning acceptance from implementation
readiness.

Labs:

- `lab/02-intermediate/01-tests-and-refactor.md`
- `lab/02-intermediate/02-spec-driven-development.md`

Core commands:

```powershell
openspec context --json
openspec new change "<change>"
openspec status --change "<change>" --json
openspec instructions <artifact> --change "<change>" --json
openspec instructions apply --change "<change>" --json
openspec validate "<change>" --type change --strict
```

### Advanced

Outcome: trace issue-to-PR automation and the Software Fabric lifecycle from an
`idea` label through accepted proposal, implementation, quality gates, and
archive readiness while distinguishing configured capabilities from observed
execution.

Labs:

- `lab/03-advanced/01-agentic-cicd.md` (optional bridge for experienced
  participants after the evidence-readiness checkpoint)
- `lab/03-advanced/02-agentic-lifecycle.md`

The standard path completes both labs. Experienced participants may continue
directly to Advanced 02 only if they can already distinguish issue/PR labels,
Actions execution, review evidence, configuration, and actual activity. Advanced
02 includes the checkpoint so this bypass cannot silently remove the evidence
literacy outcome.

Visual result: the progress page becomes a stage board and evidence ledger.
Every persona or workflow entry must cite OpenSpec, GitHub, Actions, review,
check, or commit evidence and must be marked `Observed`, `Pending`, or
`Not verifiable`.

## Capability flow

1. Prompt clarity and acceptance criteria
2. Accessible visual feedback
3. Red-green-refactor and deterministic tests
4. OpenSpec CLI artifact discovery
5. Proposal acceptance before design and implementation
6. Apply instructions and scenario-aligned validation
7. Issue and PR routing with independent evidence
8. Idea-to-proposal-to-implementation Software Fabric handoffs
9. Test, security, conditional legal, review, deploy, and operate gates
10. Archive readiness and verified spec deltas

## Workshop interface rule

The OpenSpec CLI is the participant-facing interface for OpenSpec operations.
Repository skills may support agent execution internally, but the labs do not
teach legacy slash-command wrappers as a substitute for CLI state or
instructions.

## Permission-limited participation

Not every learner can enable the coding agent, change labels, run deployment
targets, or access production evidence. Advanced labs include a read-only path:
inspect configured workflows and available records, identify the evidence that
would prove each handoff, and mark unavailable outcomes `Not verifiable`.

## Content sources

- [awesome-copilot Learning Hub](https://awesome-copilot.github.com/learning-hub/)
- [GitHub Awesome Copilot](https://github.com/github/awesome-copilot)
- [VS Code .github workflow examples](https://github.com/microsoft/vscode/tree/main/.github)
- [OpenSpec](https://github.com/Fission-AI/OpenSpec)
- [Agentic DevOps in action](https://developer.microsoft.com/blog/reimagining-every-phase-of-the-developer-lifecycle)

## Contribution rules

- Keep all participant lab links aligned with the numbered directories.
- Keep OpenSpec examples CLI-first and validate commands against the current
  installed CLI help.
- Keep the visual progress page framework-free and evidence-backed.
- Add expected outcomes and validation criteria to every lab.
- Preserve numbered historical workshop prompts under `.github/prompts/`;
  current learner instructions belong in the labs.
- Run the repository's CI-equivalent Markdown and documentation checks before
  publishing curriculum updates.
