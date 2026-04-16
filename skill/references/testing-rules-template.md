# Testing Rules: <Feature Name>

Replace all `<...>` placeholders before running `/scala-unit-test <feature-name>`.

---

## Target Classes

List each class that should be tested for this feature.

- `<ClassName>`: <one-line description of what this class does>

## Package

The fully qualified package of the implementation classes. The test files will mirror this
path under `src/test/scala/`.

```
com.example.workshop.<module>
```

## Method Signatures

List the public methods to test with their Scala signatures.

```scala
def <methodName>(<param>: <Type>): <ReturnType>
def <methodName>(<param>: <Type>): Option[<ReturnType>]
```

## Test Patterns

### Happy Path
- <Describe the normal, expected use case for each key method>
- <Another normal case if applicable>

### Error Cases
- <Describe inputs that should trigger exceptions or error states>
- <List the expected exception type where known, e.g., IllegalArgumentException>

### Boundary Conditions
- <Describe min/max values, empty inputs, zero, null where the spec calls them out>

### Edge Cases
- <Unusual input combinations or states mentioned in the product spec>

## Dependencies & Mocking

Describe external dependencies and whether they should be mocked or used directly.

- None — use the real implementation directly
- OR: mock `<DependencyClass>` because <reason, e.g., it performs I/O or has slow setup>

## Common Test Data / Fixtures

Describe any shared input objects or values that multiple tests can reuse.

Example: a default `Student("Alice", List(SubjectGrade("Math", 90)))` used across grade tests.

## Constraints

Any project-specific conventions or restrictions:

- <e.g., "Do not use Mockito — prefer constructor injection for testability">
- <e.g., "Use anonymised/synthetic data, not real names or IDs">
- <e.g., "Spark tests must set master to local[2] and disable the UI">
