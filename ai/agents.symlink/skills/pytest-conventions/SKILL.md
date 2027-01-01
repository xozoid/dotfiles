---
name: pytest-conventions
description: >
  pytest layout, parameterization, fixture, and assertion conventions. Use when
  creating, organizing, or reviewing test files for any Python project.
---

## Test file layout

Mirror the source tree under `tests/`. Keep an existing source-aligned path;
move or split it only to correct ownership or separate cohesive topics. A root
module such as `pkg/crud.py` maps to `tests/test_crud.py` without another directory.
Each source file gets at least one test file named for its module with the
`test_` prefix. Strip leading underscores
from a private module's name when the resulting name is unambiguous.
Coverage-isolate resolves this name automatically. Use `test_base.py` for
`_base.py` and avoid `test__base.py`. If stripping underscores would give
multiple modules the same test filename, use distinct filenames and explicit
test-path mappings where needed.

```
nummus/controllers/common.py  →  tests/controllers/test_common.py
nummus/models/item.py          →  tests/models/test_item.py
nummus/models/_base.py         →  tests/models/test_base.py
```

An explicit test-path mapping (for example, a mapping verified by
`pytest --iso`) may use a different test filename.

Complex source files may be split into multiple topic-focused test files inside
a sub-directory named after the source module:

```
nummus/controllers/auth/base.py   →  tests/controllers/auth/test_base.py
nummus/controllers/auth/debug.py  →  tests/controllers/auth/test_debug.py
nummus/controllers/auth/msal.py   →  tests/controllers/auth/test_msal.py
nummus/controllers/auth/top.py    →  tests/controllers/auth/test_top.py
```

Every test directory must contain an `__init__.py`.

## Web controller test files

Each Flask/HTMX controller module gets **at least three** test files:

| File                | Covers                                                       |
| ------------------- | ------------------------------------------------------------ |
| `test_contexts.py`  | Request context setup, before-request hooks, auth guards     |
| `test_endpoints.py` | HTTP route responses (status codes, HTML content, redirects) |
| `test_json.py`      | JSON / API responses and data shape                          |

Add more files for large feature areas (e.g., `test_filters.py`,
`test_exports.py`).

## Naming

- Test files: `test_<topic>.py`
- Test functions: `test_<what>_<condition>` — describe the scenario, not the
  implementation
- Fixtures: noun phrases (`web_client`, `flask_app`, `valid_html`)

## AAA structure

Every test function follows **Arrange → Act → Assert** order with exactly one
Act per function.

Do not add `# Arrange`, `# Act`, or `# Assert` phase-label comments. Use blank
lines to separate the phases when separation improves readability.

```python
def test_deposit_increases_balance(account: Account) -> None:
    account.balance = Decimal("100.00")

    account.deposit(Decimal("50.00"))

    assert account.balance == Decimal("150.00")
```

- **Arrange**: set up fixtures, state, and inputs
- **Act**: perform the single behavior under test
- **Assert**: verify the outcome; multiple assertions are fine if they all check
  the same logical result

Split independent behaviors into separate tests. Setup calls and reads or
queries used to observe an effect are not additional Acts merely because they
are calls. Do not introduce wrappers just to hide calls from the test body, or
temporary variables solely to make AAA phases occupy separate lines.

### One assert per value

Don't pack separate values into a tuple just to compare them in one assert. A
failure then reports only a position, not which field broke.

```python
# Bad
assert (handler.mailhost, handler.mailport) == ("relay.example.com", 25)

# Good
assert handler.mailhost == "relay.example.com"
assert handler.mailport == 25
```

If the value has named fields (NamedTuple, dataclass, model, result object),
assert each field with dot notation. Never compare it to a tuple literal, even
when it is a tuple at runtime. Comparing to a tuple is fine only for a plain
unnamed tuple return. To check that many fields are unchanged, compare dicts
keyed by field name so the diff names the field.

When many tests repeat the same few attribute asserts, add a one-line helper
that returns the attribute list (e.g. `rules(result)`) and assert on that.

### Split tests that share Arrange but not Assert

If one test loops over cases or checks several unrelated outcomes after the same
setup, move the setup to a fixture and write one test per outcome. Use
parametrize when the outcomes differ only by data.

Parametrized cases must share their asserts. An `if`/`else` on a parameter in
the test body, or rows that check different things (one returns, one raises),
means the cases are separate tests. Split them, and move the shared Arrange or
builder into a fixture or a private `_helper` function.

```python
# Bad
@pytest.mark.parametrize("over_limit", [False, True])
def test_write_cell_limit(over_limit: bool) -> None:
    if over_limit:
        with pytest.raises(ValueError):
            write(LIMIT + 1)
    else:
        assert read(write(LIMIT)) == LIMIT


# Good
def test_write_at_cell_limit() -> None:
    content = write(LIMIT)

    assert read(content) == LIMIT


def test_write_over_cell_limit_raises() -> None:
    with pytest.raises(ValueError):
        write(LIMIT + 1)
```

### Deduplicating Arrange with fixtures

Use fixtures when they remove repeated setup or manage a resource lifetime.
Keep one-use setup local when extraction adds indirection. Prefer a fixture
returning the arranged value; return a factory only when tests need to create
multiple or differently configured instances, or creation timing is under test.
For setup driven by test inputs,
use fixture dependencies on those parameters or indirect parameterization when
that is clearer than a callable wrapper.

```python
@pytest.fixture
def funded_account() -> Account:
    account = Account()
    account.balance = Decimal("100.00")
    return account


def test_deposit_increases_balance(funded_account: Account) -> None:
    funded_account.deposit(Decimal("50.00"))

    assert funded_account.balance == Decimal("150.00")


def test_withdraw_decreases_balance(funded_account: Account) -> None:
    funded_account.withdraw(Decimal("30.00"))

    assert funded_account.balance == Decimal("70.00")
```

### Deduplicating Act & Assert with parametrize

When the same Act + Assert logic applies to multiple input/output pairs, use
`@pytest.mark.parametrize`. Each parameter set is its own Arrange — the
decorated test runs once per row.

```python
@pytest.mark.parametrize(
    ("amount", "expected"),
    [
        (Decimal("10.00"), Decimal("110.00")),
        (Decimal("0.01"), Decimal("100.01")),
        (Decimal("100.00"), Decimal("200.00")),
    ],
)
def test_deposit_increases_balance(
    funded_account: Account,
    amount: Decimal,
    expected: Decimal,
) -> None:
    funded_account.deposit(amount)

    assert funded_account.balance == expected
```

Prefer parametrize over copying nearly-identical test functions. Parameterize
independent dimensions separately, such as operand direction and value cases;
do not duplicate every row to encode their Cartesian product. Keep correlated
inputs and expectations in the same row. Share lifecycle
contract tests across entry points when the same operation and assertions apply,
keeping them under the module that owns the behavior. Keep assertions visible;
a generic evaluator is useful only if it simplifies the complete tests.

### Reuse existing fixtures first

Before writing a fixture or building objects in a test body, read every
`conftest.py` from the test's directory up to `tests/`. Use the project's
fixtures (app, client, session, project, sample data) instead of rebuilding the
same thing locally.

Request a fixture as a test parameter. Use `@pytest.mark.usefixtures` only for
fixtures needed for a side effect whose value the test never reads.

### Fixture modules and helpers

Keep fixture definitions in the nearest applicable `conftest.py`, alongside any
pytest hooks. Put supporting classes, custom types, builders, and substantial
helper logic in a sibling `helpers.py`. Import those helpers into `conftest.py`
or tests as needed; tests must not import helpers or types from `conftest.py`.
Keep simple setup directly in the fixture instead of extracting trivial bodies
into a helper module.

Add shared fixtures when tests need repeated setup or resource management. Avoid
a catalog of unused random-value or current-date fixtures. Prefer explicit,
deterministic inputs, and add factories or clock-control fixtures when the tests
need their behavior. Reuse an existing data-directory fixture instead of adding
an alias for the same path.

### Test data: inline short, files for long

Put short input (about 20 lines or fewer, TOML, CSV, JSON, HTML, AsciiDoc,
source text) inline in the test, so the reader never has to trace between the
test and a data file. Write it as a triple-quoted string that starts with `"""\`
(see the `multiline-strings` skill), or write it to the temporary directory with
the `write_tree` fixture when the test needs files.

Put longer input, or input where a multi-file directory layout is the point, in
files under `tests/data/<topic>/`, one file per case, named after the case
(`bad_format.toml`, `missing_config.toml`). Load them in the test or a fixture.
When the data is long, don't build it in code when a file would do.

When a value in the data is derived (offsets, line numbers), generate the text
from the expected values or compute the expectation instead of hard-coding
numbers that must be counted by hand.

## Import rules

- All imports at module top level — no imports inside test functions (PLC0415)
- Use `TYPE_CHECKING` for imports only needed in annotations
- Runtime imports (used in function bodies) stay at the top level
