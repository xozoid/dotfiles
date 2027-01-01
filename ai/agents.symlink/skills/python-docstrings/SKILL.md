---
name: python-docstrings
description:
  Python docstring conventions for projects using pytest. Use when writing or
  reviewing Python source files or tests.
---

## What to document in `source`

DO add docstrings to:

- Everything except overrides

Do not add docstrings to overrides; they use the superclass documentation.

MAY add docstrings to:

- Anonymous functions

## What to document in `tests`

Document fixtures, classes, and helpers when their intent, contract, lifecycle,
or surprising setup is not clear from the name, signature, and body. Explain
why a fixture commits, changes precision, or needs unusual cleanup when that
matters to the test.

Omit docstrings that only restate a name, enumerate already typed fields, or
repeat what a short body shows. Do not add documentation-only churn to a test
rewrite. Keep useful explanations and follow explicit project docstring or
lint requirements; do not weaken checks to omit required documentation.

Do NOT add docstrings to:

- Test functions (`def test_*`)
- Module-level source files (no module docstrings)
