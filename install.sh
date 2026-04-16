#!/usr/bin/env bash
# install.sh — Install the scala-unit-test Claude Code skill into a target Scala SBT project.
#
# Usage:
#   ./install.sh [TARGET_PROJECT_DIR]
#
# If TARGET_PROJECT_DIR is omitted, installs into the current working directory.
#
# What this script does:
#   1. Copies skill/ -> <target>/.claude/skills/scala-unit-test/
#   2. Copies rules/ -> <target>/.claude/rules/  (does not overwrite existing rule files)
#   3. Merges the required sbt permissions into <target>/.claude/settings.local.json

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="${1:-$(pwd)}"

SKILL_SRC="$SCRIPT_DIR/skill"
RULES_SRC="$SCRIPT_DIR/rules"
SKILL_DEST="$TARGET/.claude/skills/scala-unit-test"
RULES_DEST="$TARGET/.claude/rules"
SETTINGS="$TARGET/.claude/settings.local.json"

echo "Installing scala-unit-test skill into: $TARGET"

# ── 1. Copy skill files ────────────────────────────────────────────────────────
mkdir -p "$SKILL_DEST/references"
cp "$SKILL_SRC/SKILL.md"         "$SKILL_DEST/SKILL.md"
cp "$SKILL_SRC/SKILL-USAGE.md"   "$SKILL_DEST/SKILL-USAGE.md"
cp "$SKILL_SRC/references/"*     "$SKILL_DEST/references/"
echo "  [ok] Skill files copied to $SKILL_DEST"

# ── 2. Copy rule files (skip if already present) ──────────────────────────────
mkdir -p "$RULES_DEST"
for rule_file in "$RULES_SRC"/*.md; do
  base="$(basename "$rule_file")"
  dest_rule="$RULES_DEST/$base"
  if [ -f "$dest_rule" ]; then
    echo "  [skip] $dest_rule already exists — not overwritten"
  else
    cp "$rule_file" "$dest_rule"
    echo "  [ok] Copied rule: $base"
  fi
done

# ── 3. Merge sbt permissions into settings.local.json ─────────────────────────
REQUIRED_PERMS=(
  'Bash(sbt test:compile *)'
  'Bash(sbt test *)'
)

# If the file doesn't exist, create a minimal valid JSON structure
if [ ! -f "$SETTINGS" ]; then
  echo '{"permissions":{"allow":[]}}' > "$SETTINGS"
  echo "  [ok] Created $SETTINGS"
fi

# Use Python (available on macOS) to merge permissions without duplicating entries
python3 - "$SETTINGS" "${REQUIRED_PERMS[@]}" <<'EOF'
import sys, json

settings_path = sys.argv[1]
new_perms = sys.argv[2:]

with open(settings_path) as f:
    data = json.load(f)

data.setdefault("permissions", {}).setdefault("allow", [])
existing = set(data["permissions"]["allow"])

added = []
for perm in new_perms:
    if perm not in existing:
        data["permissions"]["allow"].append(perm)
        added.append(perm)

with open(settings_path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")

if added:
    for p in added:
        print(f"  [ok] Added permission: {p}")
else:
    print("  [skip] All required permissions already present")
EOF

echo ""
echo "Installation complete."
echo ""
echo "Next steps:"
echo "  1. Create specs/<feature-name>/product-specs.md describing your feature"
echo "  2. Open Claude Code in $TARGET"
echo "  3. Run: /scala-unit-test <feature-name>"
