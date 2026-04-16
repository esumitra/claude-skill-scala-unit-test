# Test Specifications Template

This file shows the expected format for a generated `test-specs.md`.
The `/scala-unit-test` skill will produce a file in this structure.
You can add, edit, or remove test cases manually before re-running the skill
to generate actual test code.

---

# Test Specifications: Grade Manager

## Class: GradeManager

### Test: calculates average grade for a student with multiple subjects
- **Purpose**: verifies that the average is the arithmetic mean of all subject scores
- **Input**: a Student with three SubjectGrades — Math=90, English=80, Science=70
- **Expected**: average grade of 80.0
- **Type**: happy-path

### Test: returns zero average for a student with no subjects
- **Purpose**: verifies graceful handling of an empty subject list
- **Input**: a Student with an empty list of SubjectGrades
- **Expected**: average of 0.0 (or Option.empty depending on implementation contract)
- **Type**: boundary

### Test: throws IllegalArgumentException for a negative grade value
- **Purpose**: validates that the implementation rejects out-of-range input
- **Input**: a SubjectGrade with score = -1
- **Expected**: IllegalArgumentException is thrown
- **Type**: error-case

### Test: handles a student with a single subject correctly
- **Purpose**: ensures single-element average equals the grade itself without rounding errors
- **Input**: a Student with one SubjectGrade — Math=95
- **Expected**: average grade of 95.0
- **Type**: edge-case

### Test: returns the highest-scoring subject for a student
- **Purpose**: verifies selection of the best subject from multiple grades
- **Input**: a Student with Math=70, English=90, Science=80
- **Expected**: SubjectGrade("English", 90)
- **Type**: happy-path

## Class: Student

### Test: constructs a student with the correct name and subject list
- **Purpose**: basic construction and field access
- **Input**: name = "Alice", subjects = List(SubjectGrade("Math", 90))
- **Expected**: student.name == "Alice" and student.grades has size 1
- **Type**: happy-path

### Test: two students with the same name and grades are equal
- **Purpose**: verifies equality semantics (relevant if Student is a case class)
- **Input**: two Student instances constructed with identical arguments
- **Expected**: the two instances are equal
- **Type**: happy-path

---

## Notes on editing this file

- Add new `### Test:` blocks under the appropriate `## Class:` heading.
- Change `**Type**` to one of: `happy-path`, `error-case`, `boundary`, `edge-case`.
- The skill uses the **Test** title verbatim as the `test("...")` name in generated code — keep titles concise and readable.
- Remove placeholder tests that don't apply to your feature before regenerating.
