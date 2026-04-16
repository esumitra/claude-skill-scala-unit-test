---
name: scala-unit-test
description: >
  Use this skill when the user runs /scala-unit-test <feature-name> to generate
  ScalaTest unit tests from product specifications in a Scala SBT project. Also
  invoke when the user asks to generate, create, or write unit tests for a Scala
  feature using specs files in specs/<feature-name>/. The skill reads
  product-specs.md to produce an editable test-specs.md, then generates AnyFunSuite +
  Matchers test files, verifies compilation with sbt test:compile, runs tests with
  sbt test, and writes natural-language remediation guidance on failures. Always use
  this skill for unit test generation tasks in this project.
---

# scala-unit-test

Automates ScalaTest unit test generation from product and testing specifications.

## Inputs

All input files live in `specs/<feature-name>/`:

| File | Required | Purpose |
|---|---|---|
| `product-specs.md` | Yes | Product/feature specification — source of test cases |
| `testing-rules.md` | Yes | Implementation details: target classes, method signatures, package, test patterns |
| `test-specs.md` | No | Intermediate test case spec — generated from product-specs.md, then editable |

---

## Workflow

### Step 0 — Validate inputs

1. Confirm `specs/<feature-name>/` exists — abort with a clear message if not.
2. Confirm `specs/<feature-name>/product-specs.md` exists — abort if missing.
3. Check `specs/<feature-name>/testing-rules.md`:
   - If **missing**: copy `references/testing-rules-template.md` to `specs/<feature-name>/testing-rules.md`, then tell the user:
     > "I've created `specs/<feature-name>/testing-rules.md` from the template. Please fill in the Target Classes, Package, and Method Signatures sections, then re-run `/scala-unit-test <feature-name>`."
   - **Stop here.** Do not continue until the file is completed by the user.

### Step 1 — Resolve test-specs.md

- If `specs/<feature-name>/test-specs.md` does **not** exist → go to Step 2.
- If it **does** exist → ask the user:
  > "A `test-specs.md` already exists for this feature. Use the existing file (preserving any manual edits) or regenerate from `product-specs.md` (overwrites edits)?"
  - **(a) Use existing** → skip to Step 3.
  - **(b) Regenerate** → go to Step 2.

### Step 2 — Generate test-specs.md

Read `product-specs.md` and `testing-rules.md`. Extract test cases that cover:

- **Happy path** — expected normal behaviour for each method/function
- **Error cases** — invalid inputs, out-of-range values, missing data, expected exceptions
- **Boundary conditions** — min/max values, empty collections, zero, null where applicable
- **Edge cases** — unusual combinations or states called out in the spec

Write `specs/<feature-name>/test-specs.md` using this schema (see `references/test-specs-template.md` for a worked example):

```
# Test Specifications: <Feature Name>

## Class: <ClassName>

### Test: <concise name in plain English>
- **Purpose**: one sentence — what behaviour this test verifies
- **Input**: the inputs or pre-conditions
- **Expected**: the expected return value, state change, or exception
- **Type**: happy-path | error-case | boundary | edge-case
```

Group tests by class. Write test names as readable sentences, e.g.:
- "returns empty list when input is empty"
- "throws IllegalArgumentException for a negative grade"

### Step 3 — Check for existing test files

Read `testing-rules.md` to find the target package (e.g., `com.example.workshop.basics`).

Look for existing `*Spec.scala` files in the corresponding `src/test/scala/` directory.

If any exist, ask the user:
> "Test files already exist: [list]. Overwrite them or abort?"
- **Overwrite** → continue.
- **Abort** → stop with instructions on how to proceed.

### Step 4 — Generate Scala test files

Read both `test-specs.md` and `testing-rules.md`. For each class under test, create one `<ClassName>Spec.scala`.

**Package and location**: use the package declared in `testing-rules.md`. Mirror it under `src/test/scala/`.
- Implementation in `com.example.workshop.basics` → test at `src/test/scala/com/example/workshop/basics/<ClassName>Spec.scala`

**Standard structure**:

```scala
package com.example.workshop.<module>

import org.scalatest.funsuite.AnyFunSuite
import org.scalatest.matchers.should.Matchers

class <ClassName>Spec extends AnyFunSuite with Matchers {

  test("<descriptive name matching test-specs.md>") {
    // Arrange
    val input = ...

    // Act
    val result = ClassUnderTest.method(input)

    // Assert
    result shouldEqual expected
  }
}
```

Add `BeforeAndAfterAll` only when the spec calls for shared lifecycle (e.g., SparkSession, temp files). Do not add it speculatively.

**ScalaTest matcher idioms** — use these consistently:

| Scenario | Idiom |
|---|---|
| Value equality | `result shouldEqual expected` |
| Boolean true/false | `result shouldBe true` |
| Collection size | `result should have size 3` |
| Collection contains | `result should contain ("x")` |
| Contains all elements | `result should contain allOf ("a", "b")` |
| Exception thrown | `an [SomeException] should be thrownBy { expr }` |
| Option is Some | `result shouldBe defined` |
| Option value | `result.value shouldEqual 42` |
| Empty collection | `result shouldBe empty` |
| Greater/less than | `result should be > 0` |

Always prefer `shouldEqual` over `==` — it produces clearer failure messages. Avoid raw `assert()`.

Test method names in `test("...")` should match the **Test** titles from `test-specs.md` so the spec and code stay in sync.

### Step 5 — Compile check

Run:
```
sbt test:compile
```

If compilation **fails**:
- Display the full compiler error output.
- Point out which generated file(s) are responsible.
- **Stop. Do not run tests.** Compilation errors must be resolved before proceeding.

### Step 6 — Run tests

Run:
```
sbt test
```

This runs all unit tests, validating the new feature and checking for regressions.

If all tests **pass**: report the count and confirm success.

### Step 7 — Analyse failures

If any tests fail:

**7a. Write a remediation file**

Save to `specs/<feature-name>/remediation-<timestamp>.md` where `<timestamp>` is ISO-8601 compact format (e.g., `remediation-20260415-143022.md`):

```
# Remediation Report: <Feature Name>
Generated: <ISO-8601 timestamp>

## Failing Tests

### <Test name>
**Failure**: <what the assertion reported — actual vs. expected>
**Likely cause**: <natural-language description of what the implementation probably does wrong>
**Recommended fix**: <plain-English description of the change needed — no code>

## Summary
<Overall pattern across failures, if applicable>
```

**7b. Print the same content to the console.**

**Remediation rules**:
- Never write code or pseudocode. Describe changes in plain English.
- Attribute failures to the implementation under test, not to the tests — the tests reflect the spec.
- If a failure looks like it stems from a test generation mistake (wrong expected value, wrong method called), flag it explicitly as a possible spec ambiguity rather than an implementation bug.
- If multiple tests fail for the same underlying reason, group them under a single root cause rather than repeating the same analysis.

---

## Reference Files

- `references/test-specs-template.md` — worked example of a complete `test-specs.md`
- `references/testing-rules-template.md` — scaffold for `testing-rules.md` with all required sections
