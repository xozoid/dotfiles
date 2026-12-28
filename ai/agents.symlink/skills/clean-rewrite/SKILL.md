---
name: clean-rewrite
description: >
  Rebuild existing source or tests for clarity and consistent conventions while
  preserving behavior and meaningful coverage. Use when asked for a clean
  rewrite of a path.
---

# Clean rewrite

Treat the supplied path as the scope of a rebuild, not an incremental cleanup.
Inspect the existing code, its callers, related tests, project instructions, and
relevant available skills before changing it. Apply all skills relevant to the
work, including `pytest-conventions` and `running-tests` for Python tests.
Preserve the intent, observable behavior, public interfaces, edge cases, and
meaningful test coverage; do not remove cases merely to reduce duplication or
line count. Preserve user changes and avoid unrelated edits. If a behavior
change seems necessary, flag it rather than silently changing it.

Design the replacement from the contracts and applicable conventions. Decide
what files and abstractions the replacement needs before editing. Use the
existing implementation as evidence for behavior and coverage. Build the
replacement, transfer the behavior it must preserve, and remove superseded
files and abstractions once their replacements are in place. Keep a file or
structure only if it belongs in the resulting design.

Remove AI slop:
redundant abstractions, defensive checks unsupported by the contract, obvious
comments and docstrings, unnecessary indirection, and repetitive code. Keep
explanations and checks that convey intent or protect real invariants. Favor
clear, direct code over cleverness.

Keep rewritten files around 500 lines or fewer. Split larger files along
cohesive responsibilities or test topics, preserving imports, discovery, and
public interfaces. Do not manufacture arbitrary fragments to meet a line count;
if a sensible split is impractical, explain the exception.

## Tests

Before editing, inventory every test file in scope and identify the source
module or modules whose behavior it exercises. Design the replacement test tree
using the applicable test layout conventions. Place cross-cutting cases in the
owning modules' test paths, share fixtures or helpers where they serve multiple
modules, and remove the old test file after transferring its meaningful cases.

Use an explicit test-path mapping only when the scenarios cannot reasonably
live in the source-aligned layout. Document the concrete constraint that makes
the mapping necessary. Preserving an existing file or making isolated coverage
pass does not justify a mapping by itself. Remove mappings made redundant by
the rewrite.

Inventory the scenarios and assertions, including boundary, error, and
regression cases. Preserve their distinct coverage and verify that fixtures,
mocks, and assertions still exercise the intended behavior. Structure each test
as arrange, act, assert. Reuse existing fixtures, extract repeated setup into
fixtures, and parametrize cases that share the same act and assertions. Keep
cases with different outcomes or assertions separate. Use descriptive scenario
names and avoid conditional test logic or assertions weakened for deduplication.

## Source

Understand contracts and dependencies before refactoring. Consolidate genuine
duplication, simplify control flow, and use appropriate language and project
idioms without adding speculative abstractions or changing error handling, side
effects, ordering, or compatibility. Update related tests or imports when needed
to preserve behavior and keep the rewritten module usable.

## Verify

For a test rewrite, do a final convention pass across the entire requested
tree, including files outside the diff. Check each test file against the
source-aligned layout and verify that any remaining mapping is necessary.
Confirm that test directories and imports follow the project's rules, and
review test bodies for one act, shared assertions across parameter sets, and
fixture reuse. Compare the result with the original scenario
inventory. If a rule calls for a file move or split, verify that the cases are
still collected at their destination.

Run the relevant targeted tests, coverage checks, and applicable formatters and
linters. Where the project supports isolated coverage, verify the mappings and
isolated coverage for affected source modules. Passing tests or unchanged
aggregate coverage alone cannot verify source alignment or isolated coverage.
Investigate isolated failures in the affected modules before calling the
rewrite complete. Report any unresolved mismatches, failed checks, unverified
behavior, lost coverage, necessary scope expansion, or justified size exception.
