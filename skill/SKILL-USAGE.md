# scala-unit-test Skill — Usage Guide

Generate ScalaTest unit tests from product specifications using the `/scala-unit-test` command.

---

## Prerequisites

- SBT and Scala 2.13 environment set up
- A `specs/<feature-name>/` folder with at least `product-specs.md`

---

## Quick Start

```
/scala-unit-test <feature-name>
```

`<feature-name>` must match a folder under `specs/`. Examples:

```
/scala-unit-test grade-manager
/scala-unit-test word-count
/scala-unit-test list-basics
```

---

## Step-by-Step: First Run for a New Feature

### 1. Create the product spec

Create `specs/<feature-name>/product-specs.md` and describe what the feature does:
- What classes/objects it exposes
- What each method does
- Any constraints, validation rules, or error conditions

### 2. Run the skill for the first time

```
/scala-unit-test <feature-name>
```

Because `testing-rules.md` doesn't exist yet, the skill will:
- Scaffold `specs/<feature-name>/testing-rules.md` from a template
- Stop and ask you to fill it in

### 3. Fill in testing-rules.md

Open `specs/<feature-name>/testing-rules.md` and complete:

| Section | What to provide |
|---|---|
| **Target Classes** | The class names to test and a brief description |
| **Package** | The fully qualified package, e.g. `com.example.workshop.basics` |
| **Method Signatures** | The public methods to test with their Scala type signatures |
| **Test Patterns** | Happy path, error cases, boundary conditions, edge cases to cover |
| **Dependencies & Mocking** | Any external deps and whether to mock them |

Leave sections blank if they don't apply. The Package section is required.

### 4. Re-run the skill

```
/scala-unit-test <feature-name>
```

The skill will now:
1. Generate `specs/<feature-name>/test-specs.md` — a structured list of test cases
2. Write `src/test/scala/<package-path>/<ClassName>Spec.scala` for each class
3. Run `sbt test:compile` to verify the tests compile
4. Run `sbt test` to execute all unit tests
5. Report results — or write a remediation file if tests fail

---

## Editing Test Cases Before Code Generation

`test-specs.md` is an intermediate file you can edit manually before the skill generates code.

After the skill generates `test-specs.md`:
- Add, remove, or modify `### Test:` blocks to adjust coverage
- Change `**Type**` to one of: `happy-path`, `error-case`, `boundary`, `edge-case`
- Re-run the skill — it will ask whether to use the existing file or regenerate

This lets you refine test coverage without editing `product-specs.md`.

---

## Re-running on an Existing Feature

If `test-specs.md` or test files already exist, the skill will ask:

| Situation | Skill asks |
|---|---|
| `test-specs.md` exists | Use existing or regenerate from `product-specs.md`? |
| `*Spec.scala` files exist in `src/test/` | Overwrite or abort? |

Choose **use existing** to preserve manual edits to `test-specs.md`.
Choose **regenerate** to re-derive test cases from a updated `product-specs.md`.

---

## Folder Layout

```
specs/
└── <feature-name>/
    ├── product-specs.md          ← you write this
    ├── testing-rules.md          ← you fill in (scaffolded on first run)
    ├── test-specs.md             ← generated, then editable
    └── remediation-<ts>.md       ← written on test failure

src/test/scala/<your-package-path>/
└── <ClassName>Spec.scala         ← generated test file
```

---

## When Tests Fail

If `sbt test` reports failures, the skill:
1. Analyses the failure messages
2. Writes `specs/<feature-name>/remediation-<timestamp>.md` with:
   - Which tests failed and why
   - Natural-language description of likely root causes in the implementation
   - Recommended changes (plain English — no code)
3. Prints the same analysis to the console

The remediation report points at the **implementation**, not the tests. If you believe a
test expectation is wrong, edit `test-specs.md` and re-run.

---

## Reference Files

| File | Purpose |
|---|---|
| `references/testing-rules-template.md` | Full template with all sections explained |
| `references/test-specs-template.md` | Worked example showing the expected schema |
