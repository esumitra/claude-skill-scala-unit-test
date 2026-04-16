# claude-skill-scala-unit-test

A Claude Code skill that automates ScalaTest unit test generation from product and
testing specifications in Scala SBT projects.

## What it does

Given a plain-English product spec and a short configuration file describing the target
class and methods, the `/scala-unit-test` skill:

1. Scaffolds a `testing-rules.md` if one doesn't exist yet
2. Generates a structured `test-specs.md` listing every test case (editable before code gen)
3. Writes `*Spec.scala` files using `AnyFunSuite + Matchers` under `src/test/scala/`
4. Compiles with `sbt test:compile` and reports errors
5. Runs `sbt test` and — on failure — writes a plain-English remediation report

## Prerequisites

- Scala 2.13 + SBT project
- ScalaTest 3.2 on the test classpath
- Claude Code (Claude Sonnet or higher recommended)
- Python 3 (for the install script's JSON merge step — available by default on macOS)

## Installation

### Option A — Clone and run install script (recommended)

```bash
git clone https://github.com/<org>/claude-skill-scala-unit-test.git
cd claude-skill-scala-unit-test
./install.sh /path/to/your-scala-project
```

Or install into the current directory:

```bash
./install.sh
```

The script:
- Copies `skill/` → `<project>/.claude/skills/scala-unit-test/`
- Copies `rules/` → `<project>/.claude/rules/` (skips files that already exist)
- Merges the required `sbt` permissions into `<project>/.claude/settings.local.json`

### Option B — Git submodule (version-tracked)

```bash
cd your-scala-project
git submodule add https://github.com/<org>/claude-skill-scala-unit-test.git .claude/skills/scala-unit-test
```

Then manually add to `.claude/settings.local.json`:

```json
{
  "permissions": {
    "allow": [
      "Bash(sbt test:compile *)",
      "Bash(sbt test *)"
    ]
  }
}
```

Update to the latest skill version:

```bash
git submodule update --remote .claude/skills/scala-unit-test
```

### Option C — Global installation (experimental)

```bash
mkdir -p ~/.claude/skills/scala-unit-test
cp -r skill/* ~/.claude/skills/scala-unit-test/
```

> **Note:** Global skill discovery (`~/.claude/skills/`) is not officially documented and
> may not be supported in all Claude Code versions. You still need to add the `sbt`
> permissions to each project's `.claude/settings.local.json` individually.

## Usage

After installation, open Claude Code in your Scala project and run:

```
/scala-unit-test <feature-name>
```

where `<feature-name>` matches a folder under `specs/`. See `skill/SKILL-USAGE.md` for
a full walkthrough.

## Repository layout

```
claude-skill-scala-unit-test/
├── skill/
│   ├── SKILL.md                          ← Skill definition (Claude Code entrypoint)
│   ├── SKILL-USAGE.md                    ← User-facing quick-start guide
│   └── references/
│       ├── testing-rules-template.md     ← Scaffold for new feature config
│       └── test-specs-template.md        ← Worked example of test-specs.md format
├── rules/
│   ├── testing.md                        ← ScalaTest context rules (enhances generation)
│   └── code-style.md                     ← Scala FP style rules (enhances generation)
├── install.sh                            ← One-command installer
└── README.md
```

## Permissions granted

The installer adds two entries to `.claude/settings.local.json`:

| Permission | Purpose |
|---|---|
| `Bash(sbt test:compile *)` | Compile test sources without a manual approval prompt |
| `Bash(sbt test *)` | Run tests without a manual approval prompt |

These are the only Bash permissions added. All other commands still require approval.
