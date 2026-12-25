# Principles

The aim is code and documentation that stay maintainable. Each rule says how it
is checked. "Lint" and "CI" mean the check a project sets up when it needs the
rule; "review" means a person or a review agent.

## Code

| Rule | Checked by |
| --- | --- |
| KISS: the simplest code that meets the ticket, nothing for later | Review |
| One purpose per function and component | Lint limits on complexity, length and nesting; review |
| Modular: a module is used only through its public entry, with no cycles | CI import rules |
| Domain logic is apart from infrastructure, and vendor SDKs sit behind adapters | CI import rules |
| DRY at the third repeat, not before | Duplicate-code check; review |
| Reuse what exists before adding something new | Review |
| Clear names and strict types, no `any` | Lint and type check |
| Tests first on domain logic | Review |

State a load or size target in the ticket when scale matters. It is not a general
rule, because building for scale nobody asked for adds code to maintain.

## Documentation

Documentation means Markdown files and the comments in code.

| Rule | Checked by |
| --- | --- |
| DRY: each fact has one home, and everything else links to it | Review |
| Point to a file instead of copying its lists, schemas or constants | Review |
| Modular: one subject per file, linked from where a reader starts | Review |
| Generate reference docs from the code where a tool can, such as OpenAPI (Swagger) for APIs and TypeDoc for TypeScript | CI build |
| Never edit generated docs by hand; change the source | Review |
| Write by hand only what a generator cannot know: why, how to start, how to operate | Review |
| Code and the docs that describe it change in the same PR | Review |

DRY has no third-repeat allowance here. A copied fact goes stale, so link it from
the second use.

## Docstrings

- Required on exported functions, types and components whose name and signature
  do not already say it all.
- Say what it does, what the caller must know, and errors or side effects. Do not
  repeat parameter names or types.
- Add an example only when the usage is not obvious.

## Inline comments

- Explain why: a constraint, a workaround (with its issue link) or a surprising choice.
- Do not narrate what the line does. If it needs that, rename or split the code.
- No commented-out code. A `TODO` carries a ticket number.

Lint can check part of this: Ruff's `D` and `ERA001` rules for Python, and
`eslint-plugin-jsdoc` for TypeScript.

## Working

| Rule | Checked by |
| --- | --- |
| A plan is approved before code | Advice only |
| Conventional Commits | Git hook and CI |
| When output is wrong, fix the harness before blaming the model | Advice only |
