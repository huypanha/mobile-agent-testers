#!/usr/bin/env bash
# Installs one project's tester flow into the workspace.
# FLOW is an https zip, release:<tag>, release:<tag>@owner/repo, or project:<folder>.
# The same values can still arrive as FLOW_URL, FLOW_RELEASE, FLOW_REPO, and PROJECT.
# Copies personas.json, flow.md, and project.json. Runs nothing from the archive.
set -euo pipefail
ROOT=${GITHUB_WORKSPACE:-$PWD}
cd "$ROOT"

if [ -n "${FLOW:-}" ]; then
  case "$FLOW" in
    https://*|http://*) FLOW_URL=$FLOW ;;
    release:*)
      rest=${FLOW#release:}
      case "$rest" in
        *@*)
          FLOW_RELEASE=${rest%%@*}
          FLOW_REPO=${rest#*@}
          ;;
        *) FLOW_RELEASE=$rest ;;
      esac
      ;;
    project:*) PROJECT=${FLOW#project:} ;;
    *) echo "::error::flow must be an https zip, release:<tag>, release:<tag>@owner/repo, or project:<name>"; exit 1 ;;
  esac
fi

if [ -z "${FLOW_URL:-}" ] && [ -z "${FLOW_RELEASE:-}" ] && [ -z "${PROJECT:-}" ]; then
  exit 0
fi

install_tree() {
  local src=$1
  [ -f "$src/personas.json" ] || { echo "::error::Project flow has no personas.json ($src)"; exit 1; }
  [ -f "$src/flow.md" ] || { echo "::error::Project flow has no flow.md ($src)"; exit 1; }
  python3 - "$src/personas.json" <<'PY'
import json, sys
data = json.load(open(sys.argv[1], encoding="utf-8"))
if not isinstance(data, list) or not data:
    raise SystemExit("personas.json must be a non-empty list")
seen = set()
for persona in data:
    if not isinstance(persona, dict):
        raise SystemExit("each persona must be an object")
    pid = persona.get("id")
    platform = persona.get("platform")
    if not pid or platform not in ("android", "ios", "web"):
        raise SystemExit("each persona needs id and platform android, ios, or web")
    if pid in seen:
        raise SystemExit(f"duplicate persona id {pid}")
    seen.add(pid)
print("personas: " + ", ".join(p["id"] for p in data))
PY
  cp "$src/personas.json" "$ROOT/personas.json"
  cp "$src/flow.md" "$ROOT/flow.md"
  if [ -f "$src/project.json" ]; then
    cp "$src/project.json" "$ROOT/project.json"
  fi
  echo "Project flow installed from $src"
}

from_zip() {
  local zip=$1
  local unpack
  unpack=$(mktemp -d)
  unzip -q "$zip" -d "$unpack"
  local flow
  flow=$(find "$unpack" -name flow.md -type f ! -path '*__MACOSX*' | head -1)
  [ -n "$flow" ] || { echo "::error::Flow archive has no flow.md"; exit 1; }
  install_tree "$(dirname "$flow")"
}

if [ -n "${FLOW_URL:-}" ]; then
  tmp=$(mktemp -d)
  echo "Downloading project flow"
  curl -fL --retry 3 --retry-delay 2 --connect-timeout 20 --max-time 120 \
    -o "$tmp/flow.zip" "$FLOW_URL"
  from_zip "$tmp/flow.zip"
elif [ -n "${FLOW_RELEASE:-}" ]; then
  tmp=$(mktemp -d)
  echo "Downloading project flow from release $FLOW_RELEASE"
  gh release download "$FLOW_RELEASE" -R "${FLOW_REPO:-$GITHUB_REPOSITORY}" -p agent-test.zip -D "$tmp"
  from_zip "$tmp/agent-test.zip"
else
  case "$PROJECT" in
    *[!A-Za-z0-9_-]*) echo "::error::project must be a folder name (letters, numbers, _ or -)"; exit 1 ;;
  esac
  [ -d "$ROOT/projects/$PROJECT" ] || { echo "::error::projects/$PROJECT is not in the tester repo"; exit 1; }
  install_tree "$ROOT/projects/$PROJECT"
fi
