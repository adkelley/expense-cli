# Contributing

## Commit Style

Use a concise, high-signal commit message format that scans well in
`git log --oneline`:

```text
<symbol> <scope> - <summary>
```

Components:

- `symbol`: required change type marker
- `scope`: short subsystem, module, or concern
- `summary`: short present-tense description

## Symbols

| Symbol | Meaning | Use when |
| ------ | ------- | -------- |
| `+` | Addition | Adding a new feature, capability, or support |
| `-` | Fix | Fixing a bug or correcting behavior |
| `^` | Improvement | Improving existing functionality |
| `!` | Important | Making a breaking, API, or major behavior change |
| `>` | Refactor | Restructuring internals without behavior changes |
| `.` | Minor | Maintenance, docs, cleanup, or version bumps |

## Scopes

Keep scopes short and consistent. Common scopes for this project include:

- `cli`
- `ocr`
- `csv`
- `docs`
- `tests`
- `deps`

Multiple scopes are okay when useful:

```text
^ cli/ocr - improve receipt error handling
```

## Summary Guidelines

Write summaries that are:

- concise, ideally under 72 characters
- present tense, such as `add`, not `added`
- specific about what changed

Good:

```text
+ cli - add receipt rename command
- csv - fix USD total for non-USD receipts
^ ocr - improve Japanese receipt parsing
> cli - move rename planning into helper
. docs - add commit style guide
```

Avoid:

```text
+ stuff - update things
```

## Decision Heuristics

- Use `+` if something new exists.
- Use `-` if something was broken and is now fixed.
- Use `^` if existing behavior got better.
- Use `!` if users or API callers need to adjust.
- Use `>` if code moved or changed shape without behavior changes.
- Use `.` if the change is low-impact maintenance.

## Final Check

Before committing, check:

- Did I choose the correct symbol?
- Is the scope accurate and concise?
- Is the summary clear and present tense?
- Would this make sense in `git log --oneline`?
