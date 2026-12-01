# Lab 02: Spec-Driven Development with OpenSpec (Intermediate)

## Prerequisites

- Completed `lab/02-intermediate/01-tests-and-refactor.md`
- OpenSpec CLI available (`openspec --version`)
- The progress page at `src/workshop-progress.html`
- The repository opened and trusted in the VS Code Agents application

## Goal

Use the OpenSpec CLI as the authoritative interface for planning, applying,
and validating a real change. The CLI provides the artifact order, instructions,
paths, and readiness state; the learner and agent must not replace it with a
hand-built combined template or a legacy slash-command wrapper.

## Exercise 1 - Observe the vague-prompt baseline

Ask Copilot:

```text
Write a function that validates an email address.
```

Review the result:

- Which email formats were assumed?
- Which edge cases were omitted?
- Did it add tests?
- Which acceptance decisions are still in chat instead of a durable artifact?

Do not merge this baseline prompt into the repository. It is the comparison
point for the spec-driven run.

## Exercise 2 - Inspect the OpenSpec root

Run:

```powershell
openspec context --json
openspec list --json
openspec list --specs --json
```

Confirm that the selected root is this repository. Do not initialize a new
root or select the `agentic-shared` store for this learner change.

Choose a unique change name to avoid collisions:

```text
email-validation-<your-initials>
```

Substitute that name for `<change>` in the remaining commands.

## Exercise 3 - Create the change

Run:

```powershell
openspec new change "<change>"
openspec status --change "<change>" --json
```

Use the returned artifact list and dependencies as the plan. Do not create the
change directory manually.

For each ready artifact, run:

```powershell
openspec instructions <artifact-id> --change "<change>" --json
```

Use the returned `instruction`, `template`, `context`, `rules`, and
`resolvedOutputPath`. Inspect relevant files before writing each artifact, and
verify that the resolved path remains inside the change directory.

## Exercise 4 - Create and accept the proposal

Start with:

```powershell
openspec instructions proposal --change "<change>" --json
```

Ask the agent to draft the proposal for an email validator with:

- A narrow scope for common email address formats
- Out-of-scope formats and delivery verification explicitly listed
- At least three Given/When/Then scenarios, including an unhappy path
- Binary acceptance criteria
- UX applicability set to `false` because this CLI/library exercise has no
  visual interface

Review the proposal. The proposal must be explicitly accepted before design
starts. File existence and `openspec status` alone are not acceptance.

On the progress page, add the proposal creation as an observed artifact and keep
implementation `Pending` until acceptance is recorded.

## Exercise 5 - Complete planning through the CLI

After proposal acceptance, create the delta spec, design, and ordered tasks:

```powershell
openspec status --change "<change>" --json
openspec instructions specs --change "<change>" --json
openspec instructions design --change "<change>" --json
openspec instructions tasks --change "<change>" --json
```

Run `openspec status` again after each artifact. The final plan should define:

- `src/validate_email.py` or the implementation path selected in the design
- `tests/test_validate_email.py` or the selected test path
- Scenario-aligned tests for valid, malformed, empty, whitespace, and boundary
  inputs
- An ordered task that updates the progress page with validation evidence

If the returned instruction says an artifact is required, create it. Do not
silently skip it to reach implementation.

Accept the current proposal/spec/design/tasks set before apply. If planning
changes after acceptance, renew acceptance before implementation continues.

## Exercise 6 - Apply the accepted tasks

Inspect implementation instructions and progress:

```powershell
openspec instructions apply --change "<change>" --json
```

Read every `contextFiles` path returned by the CLI. Then implement the pending
tasks in order. If `src/validate_email.py` or `tests/test_validate_email.py`
already contains unrelated learner work, inspect and merge the change without
overwriting it.

After implementation:

```powershell
python3.14 -m pytest tests/test_validate_email.py -q
openspec validate "<change>" --type change --strict
```

Compare this result with the vague baseline. Verify each scenario against a
test rather than assuming that passing a single example proves correctness.

## Exercise 7 - Iterate on the specification

Find one meaningful gap, such as a subdomain, leading whitespace, or a boundary
length. First update the delta spec to add or modify the scenario, then update
design or tasks if required, renew acceptance if the behavior changed, and
continue apply.

Do not hide a requirement change in a later prompt. Durable behavior changes
belong in the OpenSpec artifacts.

Run again:

```powershell
openspec validate "<change>" --type change --strict
python3.14 -m pytest tests/test_validate_email.py -q
```

## Exercise 8 - Record evidence visually

Update `src/workshop-progress.html`:

- Mark OpenSpec Planning as `Complete` only when the required planning artifacts
  exist and have been accepted.
- Add evidence for `openspec status` and strict validation.
- Record the test command and result.
- Do not claim that an Architect, Developer, or QA persona ran unless the
  session or repository contains observable evidence for that handoff.

## Exercise 9 - Reflect

- Which behavior appeared only after the spec was made explicit?
- Which CLI output prevented you from guessing the next step?
- How did proposal acceptance differ from file existence?
- How would another person continue this change without your chat history?

## Success criteria

- The change was created with `openspec new change`.
- Proposal, delta spec, design, and tasks were created from CLI instructions.
- Proposal/spec acceptance is recorded before apply.
- The implementation and tests satisfy every accepted scenario.
- `openspec validate "<change>" --type change --strict` passes.
- The tests pass after the spec iteration.
- The progress page cites command or artifact evidence.
- No legacy slash-command wrapper is used.

## Suggested references

- [OpenSpec](https://github.com/Fission-AI/OpenSpec)
- `openspec --help`
- `openspec instructions --help`
- `.github/instructions/openspec-workflow.instructions.md`
- `openspec/config.yaml`
