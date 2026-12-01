# UX Brief: modernize-workshop-labs

## Experience and Scope

- Affected visual surface: `src/workshop-progress.html`, a self-contained learner-created progress page.
- In-scope outcomes: show the learner's completed and current workshop milestones, expose the Software Fabric stage sequence, and let the page be updated without a build step or backend.
- In-scope outcomes: show an evidence ledger identifying which agents or workflows were observed, with a source for each entry and an explicit pending/not-verifiable state when evidence is unavailable.
- Out of scope: authentication, persistence, dashboards fed by GitHub or OpenSpec APIs, a frontend framework, cloud hosting, animation-heavy effects, and production monitoring.

## Users, Goals, and Evidence

| User or role | Goal or task | Supporting source |
| --- | --- | --- |
| Beginner workshop participant | Confirm the welcome page renders and establish an initial progress view | Accepted proposal: visual progress artifact |
| Intermediate workshop participant | Mark prompt, test, OpenSpec planning, and verification milestones complete | Accepted proposal: progressive lab updates |
| Advanced workshop participant | Understand the current and next Software Fabric stage and identify blocked gates | Accepted proposal: idea-to-implementation and quality-gate learning outcomes |
| Facilitator | Quickly inspect a learner's stated progress without running application infrastructure | Accepted proposal: self-contained visual artifact |

## Assumptions and Open Questions

- Assumption: learners will manually update the progress state as part of each lab; impact: no API, storage, or automatic synchronization is required; blocking: no.
- Assumption: the page will be served as a static HTML file and viewed in the browser or a preview pane; impact: implementation remains dependency-free; blocking: no.
- Open question: none that changes the accepted scope.

## Journeys and Interaction States

| Journey or surface | User action | Expected response | Applicable states |
| --- | --- | --- | --- |
| Open the page | Learner opens the static file or preview | A title, instructions, and progress summary are immediately visible | Empty/initial, populated |
| Complete a beginner milestone | Learner updates the corresponding item | The page shows the milestone as complete with text or icon evidence | Success |
| Complete an intermediate milestone | Learner updates test and OpenSpec items | The page distinguishes completed, current, and not-started work | Success, in progress, not started |
| Inspect an advanced stage | Learner navigates the stage board by keyboard or pointer | The learner can identify the current stage, next handoff, and any blocked gate | Active, blocked, complete |
| Inspect session activity | Learner opens the evidence ledger | Each listed actor or workflow has an observable source and time or ordering context | Observed, pending, not verifiable |
| View the page on a narrow screen | Learner opens or resizes the page | Content reflows without hidden controls or horizontal clipping of essential information | Responsive |
| Recover from an uncertain state | Learner cannot verify a gate yet | The page presents a clearly labelled pending or blocked state rather than implying completion | Pending, blocked |

## Content and Discoverability

- The page needs a clear workshop title, short instruction for how progress is updated, a completion summary, and a visible ordered list of milestones.
- Every status must include a text label or semantic text such as `Complete`, `In progress`, `Not started`, or `Blocked`; status cannot depend on color alone.
- The current milestone and next available action must be discoverable without opening a dialog or expanding hidden content.
- The advanced stage board should use the repository's terminology consistently: proposal, design, implement, test, security, review, deploy, operate, and archive.
- The evidence ledger should separate `Actor or workflow`, `Observation`, `Evidence source`, and `State`; it must not label a configured persona or workflow as active without observable evidence.
- Error or pending language must be actionable, for example identifying which planning acceptance or gate evidence is missing.

## Accessibility and Responsive Behavior

- Target: WCAG 2.2 AA for the learner-created visual page.
- Use semantic headings, lists, landmarks, and controls; all interactive elements must be keyboard operable with a visible focus indicator.
- Text, icons, borders, and status patterns must retain sufficient contrast and must not communicate meaning through color alone.
- The layout must reflow at narrow widths and zoom levels without hiding essential status or horizontal scrolling of the page.
- Touch-specific interactions are optional because the page can be operated without custom gestures; ordinary link and control targets must remain comfortably usable.
- Reduced motion support is required if the learner adds animation; the preferred initial design is static.

## UX Acceptance Criteria

### UX-01: Visible progress summary

- Source need: learner can visually see workshop progress.
- Given: the learner opens the progress page.
- When: the page loads.
- Then: a completion summary and ordered milestone list are visible without interaction.

### UX-02: Non-color status communication

- Source need: progress must remain understandable by all learners.
- Given: one or more milestones have a status.
- When: the learner inspects the page.
- Then: complete, active, not-started, pending, or blocked state is communicated with text or semantics in addition to visual styling.

### UX-03: Keyboard and semantic navigation

- Source need: the visual artifact must be accessible.
- Given: the learner uses a keyboard to navigate the page.
- When: the learner moves through any interactive content.
- Then: semantic controls are reachable in a logical order with a visible focus state.

### UX-04: Responsive reflow

- Source need: learners use different device widths.
- Given: the page is viewed at a narrow width or increased zoom.
- When: the viewport reflows.
- Then: essential progress, stage, and gate information remains readable without essential content being clipped or requiring horizontal page scrolling.

### UX-05: Software Fabric stage visibility

- Source need: the learner can understand idea-to-implementation and later handoffs.
- Given: the learner reaches the advanced lab.
- When: the stage board is displayed.
- Then: the proposal, design, implement, test, security, review, deploy, operate, and archive sequence is visible, and the next permitted handoff can be distinguished from a blocked one.

### UX-06: Evidence-backed activity trace

- Source need: learners must identify which agents and workflows were active.
- Given: the learner records an agent or workflow in the progress page.
- When: the learner reviews the evidence ledger.
- Then: the entry includes a concrete evidence source and is marked `Observed`, `Pending`, or `Not verifiable`.

### UX-07: Configured versus observed distinction

- Source need: agent definitions and workflow files prove configuration, not execution.
- Given: an agent or workflow is configured in the repository but has no observed handoff or run evidence.
- When: the learner reviews the page.
- Then: the item is not shown as having run and the page directs the learner to the missing evidence needed to verify activity.

## Technology Risk Flags

- A framework-first implementation would add unnecessary installation and state complexity for a workshop exercise. The accepted scope remains self-contained and does not require a framework.
- Automatic GitHub or OpenSpec synchronization is intentionally out of scope; presenting it as live data would mislead learners unless separate authenticated integration work were accepted.

## QA Handoff

- QA should verify `UX-01` through `UX-07` using browser inspection, keyboard navigation, and representative evidence entries.
- Validate the static page at wide and narrow viewport sizes, including increased zoom.
- Device and assistive-technology testing is not performed during planning; report evidence actually collected during implementation and do not claim conformance from inspection alone.
