# Spec Delta

## Purpose

Defines a progressive workshop curriculum that teaches the repository's current OpenSpec CLI and Software Fabric capabilities through runnable, verifiable, and drift-resistant learning exercises.

## ADDED Requirements

### Requirement: CLI-first OpenSpec instruction

Participant-facing labs SHALL use the OpenSpec CLI as the authoritative interface for creating, inspecting, planning, applying, validating, and archiving changes.

#### Scenario: Participant follows the intermediate lab

- **GIVEN** a participant is completing an OpenSpec exercise
- **WHEN** the lab instructs the participant to perform an OpenSpec operation
- **THEN** the lab provides a direct OpenSpec CLI command
- **AND** the participant is instructed to use CLI-returned instructions as the source of truth
- **AND** no `/opsx:*` command is required.

### Requirement: Progressive capability coverage

The workshop SHALL progress from prompt quality to test-first development, CLI-driven spec development, agentic CI/CD, and the full Software Fabric lifecycle without requiring capabilities before they are introduced.

#### Scenario: A participant advances through the curriculum

- **GIVEN** a participant completes the labs in roadmap order
- **WHEN** the participant reaches an advanced lab
- **THEN** the required OpenSpec, testing, and agentic concepts have already been introduced in earlier labs.

### Requirement: Real OpenSpec change exercise

The intermediate spec-driven lab SHALL guide the participant through a real OpenSpec change using CLI-generated artifact instructions rather than a manually assembled combined specification file.

#### Scenario: Participant creates the email-validation change

- **GIVEN** the participant starts the spec-driven development exercise
- **WHEN** the participant creates and develops the email-validation change
- **THEN** the participant creates and validates the proposal, delta spec, design, and tasks artifacts for that change
- **AND** applies only after the planning artifacts and acceptance gate are complete.

### Requirement: Idea-to-implementation fabric demonstration

The advanced lifecycle lab SHALL demonstrate how an issue labelled `idea` advances through proposal creation and acceptance into implementation through the Software Fabric handoffs.

#### Scenario: Idea proceeds through accepted planning

- **GIVEN** a learner creates an idea issue and applies the `idea` label
- **WHEN** the Product Owner stage produces the proposal and the proposal is accepted
- **THEN** the learner can inspect the resulting planning artifacts
- **AND** identify the `stage:design` and `stage:implement` handoffs
- **AND** begin implementation only after required planning acceptance is evidenced.

#### Scenario: Idea lacks required planning acceptance

- **GIVEN** a proposal or required planning artifact has not been accepted
- **WHEN** the learner is asked to advance to implementation
- **THEN** the lab instructs the learner to stop and resolve the planning gate
- **AND** implementation does not proceed.

### Requirement: Quality-gate coverage

The advanced curriculum SHALL explain the Software Fabric handoffs for implementation, tests, security, conditional legal review, code review, deployment, operations, and archive, including the evidence that permits or blocks each handoff.

#### Scenario: Participant evaluates a stage transition

- **GIVEN** an advanced lab change is at a Software Fabric stage
- **WHEN** the participant evaluates the next handoff
- **THEN** the participant identifies the responsible persona, required evidence, and blocking conditions
- **AND** does not bypass a failing mandatory gate.

### Requirement: Shared asset ownership awareness

The curriculum SHALL distinguish repo-local OpenSpec work and lab customization from reusable assets managed by `ralphke/agentic-shared`.

#### Scenario: Participant considers changing a managed asset

- **GIVEN** a participant identifies a behavior documented by the workshop
- **WHEN** that behavior is owned by a managed shared agent, skill, prompt, instruction, or workflow
- **THEN** the participant is directed to the upstream shared-asset workflow
- **AND** is not instructed to edit the managed file in place.

#### Scenario: Consumer-specific workflow is protected

- **GIVEN** a workflow validates files or behavior unique to this workshop repository
- **WHEN** managed assets are synchronized from `agentic-shared`
- **THEN** the consumer-specific workflow path is declared in `protected_paths`
- **AND** synchronization preserves the downstream workflow
- **AND** reusable managed workflows continue to synchronize normally.

### Requirement: Workshop navigation accuracy

Workshop documentation SHALL reference lab paths that exist in the repository and SHALL name the numbered curriculum directories consistently.

#### Scenario: Repository renames a lab directory

- **GIVEN** the workshop lab directories have numbered prefixes
- **WHEN** documentation links or prerequisites reference a lab
- **THEN** each reference uses the existing repository path
- **AND** no obsolete unnumbered lab path remains in participant-facing documentation.

### Requirement: Curriculum drift validation

The CI workflow SHALL detect missing required labs, obsolete lab-directory references, and participant-facing legacy `/opsx:*` commands.

#### Scenario: Legacy command is added to a lab

- **GIVEN** a participant-facing lab contains a new `/opsx:*` instruction
- **WHEN** CI validates the workshop documentation
- **THEN** CI fails with a diagnostic identifying the legacy command and file
- **AND** the change cannot merge through the workshop validation job.

### Requirement: Learner-visible progress

The curriculum SHALL guide learners to create and incrementally update a self-contained visual progress page without requiring a framework, backend, or cloud service.

#### Scenario: Progress page is usable and informative

- **GIVEN** a learner opens the workshop progress page
- **WHEN** the learner inspects the page by pointer, keyboard, or a narrow viewport
- **THEN** the completion summary and ordered milestones are visible
- **AND** statuses use text or semantics in addition to color
- **AND** essential content reflows without clipping or horizontal page scrolling.

#### Scenario: Progress page shows Software Fabric state

- **GIVEN** a learner reaches the advanced lifecycle lab
- **WHEN** the learner updates the progress page for the current stage
- **THEN** the Software Fabric sequence is visible from proposal through archive
- **AND** the next permitted handoff is distinguishable from a blocked handoff
- **AND** UX criteria UX-01, UX-02, UX-04, and UX-05 are satisfied.

#### Scenario: Progress page supports keyboard access

- **GIVEN** the progress page contains an interactive control
- **WHEN** a learner navigates with a keyboard
- **THEN** the control is reachable in a logical order with a visible focus state
- **AND** UX-03 is satisfied.

### Requirement: Evidence-backed activity observation

The curriculum SHALL teach learners to distinguish configured agents and workflows from activity actually observed during an agentic-coding session.

#### Scenario: Learner records an observed persona

- **GIVEN** a learner observes a persona handoff in session or repository evidence
- **WHEN** the learner adds the persona to the progress page
- **THEN** the entry cites concrete evidence such as an artifact, stage label, handoff comment, review, check result, Action run, or commit
- **AND** the entry is marked Observed, Pending, or Not verifiable
- **AND** UX-06 is satisfied.

#### Scenario: Configured workflow has not run

- **GIVEN** a workflow file or agent definition exists in the repository
- **WHEN** the learner cannot find run or handoff evidence for it
- **THEN** the progress page does not claim the workflow or agent was active
- **AND** identifies the evidence that remains missing
- **AND** UX-07 is satisfied.
