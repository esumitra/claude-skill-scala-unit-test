# Scala Unit Testing Guidelines (ScalaTest)

## Test Structure and Organization

### Test Suite Style
- Use `AnyFunSuite` with `Matchers` for standard unit tests
- Organize tests in the same package structure as the code under test
- Name test files with `Spec` suffix (e.g., `ListBasicsSpec` for `ListBasics`)
- Place test files in `src/test/scala/` directory

### Test Naming
- Use descriptive test names that explain behavior, not implementation
- Format: `"methodName behavior/scenario"`
- Examples:
  - `test("squares maps each element")`
  - `test("evens filters only even numbers")`
  - `test("sum reduces or returns 0 for empty list")`

## Assertions and Matchers

### Use ScalaTest Matchers
- Prefer `shouldEqual` over `assert` for equality checks
- Use expressive matchers: `shouldBe`, `should contain`, `should have size`
- Chain matchers for complex assertions
- Examples:
  ```scala
  result shouldEqual expectedValue
  list should contain theSameElementsAs expected
  option shouldBe defined
  collection should have size 5
  ```

### Test Edge Cases
- Always test empty collections (empty lists, None, empty strings)
- Test boundary conditions (min/max values, zero, negative numbers)
- Test error conditions and exception paths
- Examples from project:
  ```scala
  ListBasics.sum(Nil) shouldEqual 0
  ListBasics.wordCounts(List("Hello", "hello", "  ", "WORLD", "world"))
  ```

## Test Design Principles

### Pure Functions First
- Prefer testing pure functions that return values
- Avoid testing functions with side effects when possible
- If side effects are necessary, isolate them and verify outcomes
- Unit tests should be deterministic and repeatable

### Single Responsibility
- Each test should verify one specific behavior
- Keep tests focused and simple
- Use multiple tests for multiple behaviors
- Bad: `test("validates all operations")` - too broad
- Good: `test("validates sum operation for positive numbers")`

### Test Independence
- Tests should not depend on execution order
- Each test should set up its own test data
- Avoid shared mutable state between tests
- Use `beforeEach`/`afterEach` only when necessary

## Test Data Management

### Inline Test Data
- Define test data directly in test methods for clarity
- Use descriptive variable names that explain purpose
- Example:
  ```scala
  test("wordCounts normalizes case and ignores empties") {
    val input = List("Hello", "hello", "  ", "WORLD", "world")
    val expected = Map("hello" -> 2, "world" -> 2)
    ListBasics.wordCounts(input) shouldEqual expected
  }
  ```

### Shared Test Fixtures
- Use `val` fields for immutable test fixtures shared across tests
- Keep fixtures minimal and relevant to multiple tests
- Document why fixtures are shared

## Functional Testing Patterns

### Test Collection Operations
- Verify transforms preserve properties (e.g., map preserves size)
- Test with empty collections
- Test with single-element collections
- Test with multiple elements

### Test Type Safety
- Rely on compile-time type checking
- Don't write tests that only verify types compile
- Focus on runtime behavior and business logic

### Test Higher-Order Functions
- Test with different function arguments
- Include edge cases in function arguments
- Example:
  ```scala
  test("map applies function to all elements") {
    val double = (x: Int) => x * 2
    list.map(double) shouldEqual expected
  }
  ```

## Coverage Guidelines

### Minimum Coverage Targets
- Aim for >90% line coverage on business logic
- Aim for >80% branch coverage
- 100% coverage on critical paths (money, security, data integrity)
- Don't write tests just to increase metrics - focus on value

### What to Test Thoroughly
- Public API methods
- Complex business logic
- Error handling and edge cases
- Data transformations
- Parsing and validation logic

### What Not to Test
- Private implementation details (test behavior, not internals)
- Trivial getters/setters
- Framework or library code
- Auto-generated code

## Performance and Resource Management

### Keep Tests Fast
- Unit tests should complete in milliseconds
- Avoid I/O operations (file, network, database)
- Use in-memory data structures
- Mock external dependencies

### Resource Cleanup
- Close resources in tests (even test resources)
- Use `try`/`finally` or resource management patterns
- Verify cleanup happens even when tests fail

## Common Anti-Patterns to Avoid

### Don't
- ❌ Write tests that depend on external state
- ❌ Use Thread.sleep or time-based assertions
- ❌ Test multiple unrelated things in one test
- ❌ Copy-paste test code (use helpers or fixtures)
- ❌ Ignore test failures or comment out failing tests
- ❌ Write tests after deployment/release
- ❌ Use production data in tests

### Do
- ✅ Write tests before or alongside code (TDD/BDD)
- ✅ Keep tests simple and readable
- ✅ Use descriptive test names
- ✅ Test behavior, not implementation
- ✅ Run tests frequently during development
- ✅ Fix broken tests immediately
- ✅ Review test code as carefully as production code

## Error Handling Tests

### Testing Exceptions
```scala
test("throws exception for invalid input") {
  an [IllegalArgumentException] should be thrownBy {
    MyService.process(invalidData)
  }
}
```

### Testing Option/Either/Try
```scala
test("returns None for missing key") {
  cache.get("missing") shouldBe None
}

test("returns Left for validation error") {
  validator.validate(badInput) should matchPattern {
    case Left(ValidationError(_)) =>
  }
}
```

## Documentation in Tests

### When to Add Comments
- Document complex test scenarios
- Explain non-obvious test data choices
- Reference bug tickets or requirements
- Don't comment obvious test logic

### Self-Documenting Tests
- Prefer clear test names over comments
- Use descriptive variable names
- Extract helper methods with meaningful names

## Running Tests

### Local Development
- Run `sbt test` for all tests
- Run `sbt testOnly com.example.MySpec` for specific test
- Run tests in watch mode: `sbt ~test`

### CI/CD Integration
- All tests must pass before merge
- No committed code should break tests
- Test failures block deployment
- Monitor test execution time trends
