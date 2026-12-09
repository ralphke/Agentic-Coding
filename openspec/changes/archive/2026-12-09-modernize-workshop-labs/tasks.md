# Tasks

## 1. Beginner visual progress foundation

- [x] 1.1 Rewrite `lab/01-beginner/01-copilot-foundations.md` to direct learners to create `src/workshop-progress.html`, with a visible summary, ordered milestones, semantic status text, keyboard access, and responsive reflow; verify the documented acceptance checks cover UX-01 through UX-04.
- [x] 1.2 Add beginner instructions for recording only evidence-backed completion and for distinguishing `Complete`, `In progress`, `Not started`, `Pending`, and `Blocked`; verify the lab explains why configured agents are not proof of execution.
- [x] 1.3 Add facilitator-independent browser checks and a final learner reflection for the progress page; verify the lab uses only a self-contained static file and requires no backend or framework.

## 2. Intermediate feedback and test workflow

- [x] 2.1 Update `lab/02-intermediate/01-tests-and-refactor.md` to use the repository's actual test exercise paths and commands; verify every prompt and file reference resolves in the repository.
- [x] 2.2 Connect the red-green-refactor milestones to the learner progress page, including test evidence and a review checkpoint; verify the learner can update the page without claiming unobserved agent activity.
- [x] 2.3 Add a concise OpenSpec preparation checkpoint that introduces change artifacts as durable evidence; verify the lab remains focused on testing and refactoring rather than replacing the spec-driven lab.

## 3. CLI-first spec-driven workflow

- [x] 3.1 Rewrite `lab/02-intermediate/02-spec-driven-development.md` around `openspec new change`, `openspec status`, `openspec instructions`, `openspec instructions apply`, and `openspec validate`; verify every participant-facing OpenSpec operation is a direct CLI command and no `/opsx:*` command appears.
- [x] 3.2 Use the email-validation baseline and a real learner-selected change name, including collision guidance and a proposal-acceptance gate before implementation; verify the lab produces proposal, specs, design, and tasks through CLI-generated instructions.
- [x] 3.3 Add apply, test, verification, spec-iteration, and progress-page update steps tied to observable evidence; verify the success criteria require strict OpenSpec validation and scenario-aligned tests.
- [x] 3.4 Remove or replace stale references to hand-built combined templates and command skills; verify every suggested reference is either valid and learner-relevant or removed.

## 4. Agentic CI/CD learning flow

- [x] 4.1 Update `lab/03-advanced/01-agentic-cicd.md` to build on an accepted OpenSpec change and distinguish issue routing, Copilot assignment, CI execution, PR review, and merge evidence; verify the lab does not assume assignment or workflow success without checking it.
- [x] 4.2 Add an activity-identification exercise using labels, comments, Actions runs, check results, reviews, task checkboxes, and commit attribution; verify configured agent/workflow files are explicitly described as configuration evidence only.
- [x] 4.3 Extend the progress page instructions with a Software Fabric stage and evidence-ledger view; verify the lab covers UX-02, UX-05, UX-06, and UX-07.

## 5. Full Software Fabric lifecycle

- [x] 5.1 Rewrite `lab/03-advanced/02-agentic-lifecycle.md` to start from an `idea` issue and trace `stage:proposal`, proposal acceptance, required UX/design planning, `stage:design`, and the approved handoff to `stage:implement`; verify implementation is blocked before acceptance.
- [x] 5.2 Add test, security, conditional legal, review, deploy, operate, and archive handoffs with the responsible persona, stage label, required evidence, and blocking conditions; verify the lab matches `.github/agents/` and `.github/workflows/sdlc-orchestrator.yml`.
- [x] 5.3 Provide GitHub-enabled and permission-limited observation paths so learners do not fabricate a successful deployment or persona execution; verify the fallback path uses read-only artifact and workflow evidence.
- [x] 5.4 Add shared/local ownership guidance that uses `openspec` for consumer-project work and names `--store agentic-shared` as a read-only maintainer distinction; verify learners are not directed to edit managed shared assets in place.
- [x] 5.5 Add an advanced progress-page checkpoint for each stage and its evidence source; verify `UX-01` through `UX-07` can be evaluated from the instructions.

## 6. Curriculum navigation and roadmap

- [x] 6.1 Update `doc/workshop-roadmap.md` to show the capability progression, visual progress artifact, CLI-first OpenSpec interface, idea-to-implementation gate, and accurate numbered lab paths; verify every listed path exists.
- [x] 6.2 Update learner-facing references in `README.md`, `.github/copilot-instructions.md`, `wiki/FAQ.md`, and other discovered navigation files when their paths or flow descriptions are stale; verify no obsolete `lab/beginner`, `lab/intermediate`, or `lab/advanced` reference remains.
- [x] 6.3 Update `doc/setup.md` only where needed to state the OpenSpec CLI and browser-preview prerequisites used by the revised labs; verify the setup checklist matches commands actually taught.
- [x] 6.4 Mark Advanced 01 as an optional bridge for experienced participants and add an evidence-readiness checkpoint to Advanced 02; verify the roadmap, labs, and README describe the same bypass rules.

## 7. Curriculum drift validation

- [x] 7.1 Update the consumer-local workshop structure list in `.github/workflows/ci.yml` to enumerate all five required labs exactly once and protect it in `.agentic-shared.yml`; verify the CI script fails if any required lab is missing and manifest validation permits the protected path.
- [x] 7.2 Add CI checks for obsolete unnumbered lab paths and participant-facing `/opsx:*` commands; verify negative fixture commands or an equivalent local reproduction produce the expected failure.
- [x] 7.3 Add CI assertions for the core OpenSpec CLI commands and progress-page filename in the relevant labs; verify a missing required command is reported with the file and expected command.

## 8. Integration verification

- [x] 8.1 Run strict OpenSpec validation for `modernize-workshop-labs` and resolve every finding; verify `openspec validate modernize-workshop-labs --type change --strict --json` succeeds.
- [x] 8.2 Run repository Markdown/path checks and the new CI-equivalent documentation checks; verify all links, obsolete-path checks, and legacy-command checks pass.
- [x] 8.3 Inspect the final lab sequence against every delta scenario and UX-01 through UX-07; verify the completion matrix is recorded in the implementation summary.
- [x] 8.4 Run the existing workshop-focused tests and CI-local checks without changing unrelated untracked learner files; verify failures caused by the documentation change are resolved.

## Workflow follow-up

- Obtain acceptance of the full proposal, UX brief, spec, design, and tasks before requesting apply.
- After implementation, run verification, security, review, deployment/operational checks as applicable, and only then consider archiving the change.
