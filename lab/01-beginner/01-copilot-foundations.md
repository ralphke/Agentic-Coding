# Lab 01: Copilot Foundations (Beginner)

## Prerequisites

- **Primary IDE:** [VS Code Agents application](https://code.visualstudio.com/docs/copilot/agents-app) (see `doc/setup.md`)
- GitHub account with an active Copilot subscription
- This repository cloned and trusted in the Agents app
- A browser or VS Code HTML preview

## Goal

Use Copilot to turn a clear prompt into a small, self-contained visual artifact.
You will create a progress page that you keep updating throughout the workshop,
so later agentic concepts have a visible result rather than existing only in chat.

## What you will create

Create `src/workshop-progress.html`. It will contain:

- A clear workshop title and short explanation
- A completion summary or progress meter
- Ordered milestone checkboxes
- Text labels for `Complete`, `In progress`, `Not started`, `Pending`, and
  `Blocked`
- A small evidence table with `Actor or workflow`, `Observation`,
  `Evidence source`, and `State`
- Semantic HTML, visible keyboard focus, and a responsive layout

Do not add a framework, package installation, backend, or external dashboard.

## Exercise 1 - Establish the prompt contract

Before asking for code, define:

- The problem: you need a visible way to track workshop progress
- The users: a workshop learner and facilitator
- Inputs: milestone status and evidence the learner records manually
- Outputs: a readable browser page with progress and evidence
- Constraints: one static file, no backend, no framework, keyboard usable
- Acceptance checks: the page renders, status is not color-only, and content
  reflows at a narrow width

Ask Copilot:

```text
Create src/workshop-progress.html as a self-contained workshop dashboard.
Include semantic HTML, embedded CSS, and only the small inline JavaScript needed
to update a progress summary from milestone checkboxes.

The page must show:
- A workshop title and short instructions
- Ordered milestones for Foundations, Testing, OpenSpec Planning, and
  Software Fabric
- Text statuses: Complete, In progress, Not started, Pending, and Blocked
- An evidence table with columns: Actor or workflow, Observation, Evidence
  source, and State
- An initial Foundations row marked In progress

Keep it framework-free and backend-free. Make keyboard focus visible, avoid
communicating status through color alone, and reflow on narrow screens.
```

Review the generated diff. Do not accept code that you cannot explain or that
adds unrelated dependencies.

## Exercise 2 - Verify the visual result

1. Open `src/workshop-progress.html` in a browser or HTML preview.
2. Confirm the title, progress summary, milestones, and evidence table are
   visible without opening a hidden panel.
3. Use the `Tab` key to move through the checkbox controls. Confirm focus is
   visible and the order is logical.
4. Make the viewport narrow or zoom in. Confirm essential content remains
   readable without horizontal page scrolling.
5. Toggle a milestone and confirm the visible summary changes.

If a criterion fails, revise the prompt or generated file before continuing.

## Exercise 3 - Distinguish configuration from evidence

Add this note to the first evidence row:

```text
The presence of .github/agents/ or .github/workflows/ proves configuration,
not that a particular agent or workflow ran in this session.
```

During later labs, record an agent or workflow only when you have observable
evidence, such as:

- An OpenSpec artifact or `openspec status` result
- A GitHub stage label or handoff comment
- A GitHub Actions run or check result
- A pull-request review
- A task checkbox or commit

Use `Observed`, `Pending`, or `Not verifiable` in the evidence table. Do not
infer execution from a file existing in the repository.

## Exercise 4 - Improve the prompt, not only the output

Ask Copilot for a review without edits:

```text
Review src/workshop-progress.html against these requirements only:
- visible progress summary
- text-based non-color statuses
- semantic keyboard navigation and focus
- responsive reflow
- evidence entries that do not claim execution without a source

For each item, report pass, fail, or not observable, and cite the relevant line.
Do not modify the file.
```

Fix only the accepted findings, then repeat the browser checks.

## Exercise 5 - Record your first milestone

Mark Foundations as `Complete` only after:

- The page renders.
- The keyboard and narrow-screen checks pass.
- You can point to an acceptance criterion for the generated result.

Add an evidence row for this lab using the local file or browser observation as
the evidence source. Leave Software Fabric as `Not started`.

## Success criteria

- `src/workshop-progress.html` exists and is self-contained.
- The progress summary and ordered milestones are visible.
- Status is communicated with text or semantics, not color alone.
- Keyboard navigation and focus are visible.
- The page reflows at a narrow width without clipping essential content.
- The evidence table distinguishes configured capabilities from observed
  activity.
- You can explain how each prompt revision improved the result.

## Reflection

- Which requirement was easiest for the agent to miss?
- Which evidence would be insufficient to claim that an agent ran?
- How will the progress page help you validate later Software Fabric stages?

## Suggested references

- `doc/setup.md`
- [awesome-copilot Learning Hub](https://awesome-copilot.github.com/learning-hub/)
- [GitHub Awesome Copilot](https://github.com/github/awesome-copilot)
