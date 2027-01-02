---
name: multiline-strings
description: >
  Layout of multiline string literals in Python source and tests. Use when
  writing or editing inline test data, fixtures text, any triple-quoted
  string that is not a docstring, or a string split across adjacent literals.
---

## Start with an escaped newline

Open a multiline string with `"""\` so the first content line starts on the line
after the quotes and the string has no leading blank line.

```python
text = """\
= Document title

== Decision
"""
```

Applies to every triple-quoted data string. It does not apply to docstrings.

## Placement

Prefer indenting the text with the surrounding code and dedenting it. If that
would make lines too long, put the text at column zero instead. Pass it straight
to a call when it is the only argument:

```python
result = scan("""\
# Verifies: FS-CF-001
assert True
""")
```

## dedent

Use `textwrap.dedent("""\ ... """)` for indented text unless the caller already
dedents it. Keep the `\` after the quotes whether the text is indented or at
column zero.

## Adjacent literals

When splitting a string across adjacent literals, the space between words ends
the earlier line. No continuation line starts with a space.

```python
doc="UTC time the imported data was last updated, as of the last "
"successful run",
```
