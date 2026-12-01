# Lab 01: Tests and Refactor Loop (Intermediate)

## Prerequisites

- **Primary IDE:** [VS Code Agents application](https://code.visualstudio.com/docs/copilot/agents-app)
- Completed `lab/01-beginner/01-copilot-foundations.md`
- Opened `src/workshop-progress.html` from the beginner lab
- The devcontainer or native Python test environment from `doc/setup.md`

## Goal

Use Copilot to drive a red-green-refactor cycle with observable test evidence,
then record that evidence on the learner progress page.

## Exercise 1 - Establish the behavior

Create or confirm a small function at `src/util/tag_normalizer.py` with an
unimplemented `normalize_tags` function documented to:

- Return an empty list for `None`, an empty string, or whitespace
- Split comma-separated tags
- Trim and lowercase each tag
- Ignore empty entries
- Remove duplicates while preserving first occurrence

If the file already exists from another session, inspect it rather than
overwriting unrelated learner work.

## Exercise 2 - Write failing tests first

Ask Copilot:

```text
Create or update tests/test_tag_normalizer.py for the documented normalize_tags
behavior in src/util/tag_normalizer.py.

Cover:
- None returns an empty list
- Empty or whitespace-only strings return an empty list
- Comma-separated tags are trimmed and lowercased
- Empty tags are ignored
- Duplicates are removed while preserving first occurrence

Create the smallest implementation stub needed for the tests to import, but do
not implement normalize_tags yet. Run:

python3.14 -m pytest tests/test_tag_normalizer.py -q

Explain whether each failure is caused by the unimplemented behavior rather than
a malformed test. Do not fix the implementation.
```

Stop after the failing run. Record the failing result as evidence on
`src/workshop-progress.html`; the observation is the command and its result,
not merely that the test file exists.

## Exercise 3 - Make the tests pass

Ask Copilot:

```text
Implement only the minimum code needed in src/util/tag_normalizer.py for
tests/test_tag_normalizer.py to pass.

Preserve the documented behavior, public signature, and edge cases. Do not add
unrelated features or refactor yet.

Run:

python3.14 -m pytest tests/test_tag_normalizer.py -q

Map each implementation choice to a test.
```

Mark the Testing milestone as `In progress` or `Complete` according to the
actual test result. `Pending` means you have not collected the result yet;
`Blocked` means a requirement or environment issue prevents the next step.

## Exercise 4 - Refactor with behavior protected

Ask Copilot:

```text
Refactor normalize_tags without changing its documented behavior or public
signature. Improve readability and remove unnecessary complexity only.

Then run:

python3.14 -m pytest tests/test_tag_normalizer.py -q

Compare the result with the previous passing run and explain whether behavior
was preserved.
```

If behavior changes, revert or correct the refactor before updating the progress
page to `Complete`.

## Exercise 5 - Review

Request a read-only review:

```text
Review src/util/tag_normalizer.py and tests/test_tag_normalizer.py without
editing them. Produce a checklist for requirement coverage, edge cases, test
isolation, test-name clarity, readability, accidental API changes, and missing
assertions. Cite the file and line for every finding.
```

Do not treat the review as proof that a repository Code Reviewer workflow ran.
Add an evidence row describing this as a local review observation and cite the
file review or session output.

## Exercise 6 - Prepare for durable specifications

The red-green-refactor loop proved behavior with tests. The next lab makes the
requirements durable across agent handoffs with OpenSpec.

On the progress page:

1. Mark Testing complete only if the final test run passed.
2. Mark OpenSpec Planning as `Not started` or `In progress`.
3. Add the test command and result to the evidence ledger.
4. Keep unobserved personas and workflows as `Pending` or `Not verifiable`.

## Success criteria

- Tests fail because the behavior is unimplemented, then pass after the
  minimum implementation.
- The refactor preserves the passing behavior.
- Every review finding cites a file and line.
- You can trace the implementation change to a test or documented requirement.
- The progress page contains actual test evidence rather than an inferred
  agent claim.

## Suggested references

- `src/workshop-progress.html`
- [awesome-copilot Learning Hub: Testing](https://awesome-copilot.github.com/learning-hub/)
- [GitHub Awesome Copilot](https://github.com/github/awesome-copilot)
